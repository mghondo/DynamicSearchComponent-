import { LightningElement, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import searchAccounts from '@salesforce/apex/AccountSearchController.searchAccounts';
import getIndustryPicklistValues from '@salesforce/apex/AccountSearchController.getIndustryPicklistValues';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const COLUMNS = [
    {
        label: 'Account Name',
        fieldName: 'Name',
        type: 'text',
        sortable: true
    },
    {
        label: 'Industry',
        fieldName: 'Industry',
        type: 'text',
        sortable: true
    },
    {
        label: 'State',
        fieldName: 'BillingState',
        type: 'text',
        sortable: false
    },
    {
        label: 'City',
        fieldName: 'BillingCity',
        type: 'text',
        sortable: false
    },
    {
        label: 'Phone',
        fieldName: 'Phone',
        type: 'phone',
        sortable: false
    },
    {
        label: 'Annual Revenue',
        fieldName: 'AnnualRevenue',
        type: 'currency',
        sortable: true,
        cellAttributes: {
            alignment: 'left'
        }
    },
    {
        label: 'Created Date',
        fieldName: 'CreatedDate',
        type: 'date',
        sortable: true,
        typeAttributes: {
            year: 'numeric',
            month: 'short',
            day: '2-digit'
        }
    },
    {
        type: 'action',
        typeAttributes: {
            rowActions: [
                {
                    label: 'View Record',
                    name: 'view_record'
                }
            ]
        }
    }
];

export default class AccountSearch extends NavigationMixin(LightningElement) {
    @track accounts = [];
    @track searchTerm = '';
    @track selectedIndustry = '';
    @track selectedState = '';
    @track sortBy = 'Name';
    @track sortDirection = 'asc';
    @track currentPage = 1;
    @track totalPages = 0;
    @track totalCount = 0;
    @track isLoading = false;
    @track industryOptions = [];

    columns = COLUMNS;
    pageSize = 10;
    searchTimeout;

    connectedCallback() {
        this.loadAccounts();
    }

    @wire(getIndustryPicklistValues)
    wiredIndustryValues({ error, data }) {
        if (data) {
            this.industryOptions = [
                { label: 'All Industries', value: '' },
                ...data.map(industry => ({
                    label: industry,
                    value: industry
                }))
            ];
        } else if (error) {
            this.showError('Error loading industry values', error.body?.message);
        }
    }

    get hasData() {
        return this.accounts && this.accounts.length > 0;
    }

    get isFirstPage() {
        return this.currentPage <= 1;
    }

    get isLastPage() {
        return this.currentPage >= this.totalPages;
    }

    handleSearchChange(event) {
        this.searchTerm = event.target.value;
        this.debounceSearch();
    }

    handleIndustryChange(event) {
        this.selectedIndustry = event.target.value;
        this.resetPaginationAndSearch();
    }

    handleStateChange(event) {
        this.selectedState = event.target.value;
        this.debounceSearch();
    }

    handleSort(event) {
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.resetPaginationAndSearch();
    }

    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        
        if (actionName === 'view_record') {
            this.navigateToRecord(row.Id);
        }
    }

    handlePrevious() {
        if (!this.isFirstPage) {
            this.currentPage--;
            this.loadAccounts();
        }
    }

    handleNext() {
        if (!this.isLastPage) {
            this.currentPage++;
            this.loadAccounts();
        }
    }

    debounceSearch() {
        clearTimeout(this.searchTimeout);
        this.searchTimeout = setTimeout(() => {
            this.resetPaginationAndSearch();
        }, 300);
    }

    resetPaginationAndSearch() {
        this.currentPage = 1;
        this.loadAccounts();
    }

    async loadAccounts() {
        this.isLoading = true;
        
        try {
            const result = await searchAccounts({
                searchTerm: this.searchTerm,
                industry: this.selectedIndustry,
                state: this.selectedState,
                sortField: this.sortBy,
                sortDirection: this.sortDirection,
                pageSize: this.pageSize,
                pageNumber: this.currentPage
            });

            this.accounts = result.records || [];
            this.totalCount = result.totalCount || 0;
            this.totalPages = result.totalPages || 0;

        } catch (error) {
            this.showError('Error searching accounts', error.body?.message);
            this.accounts = [];
            this.totalCount = 0;
            this.totalPages = 0;
        } finally {
            this.isLoading = false;
        }
    }

    navigateToRecord(recordId) {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                objectApiName: 'Account',
                actionName: 'view'
            }
        });
    }

    showError(title, message) {
        const event = new ShowToastEvent({
            title: title,
            message: message || 'An unexpected error occurred',
            variant: 'error'
        });
        this.dispatchEvent(event);
    }
}