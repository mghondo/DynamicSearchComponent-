public with sharing class AccountSearchController {
    
    public class SearchResult {
        @AuraEnabled public List<Account> records { get; set; }
        @AuraEnabled public Integer totalCount { get; set; }
        @AuraEnabled public Integer totalPages { get; set; }
        
        public SearchResult(List<Account> records, Integer totalCount, Integer totalPages) {
            this.records = records;
            this.totalCount = totalCount;
            this.totalPages = totalPages;
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static SearchResult searchAccounts(
        String searchTerm, 
        String industry, 
        String state, 
        String sortField, 
        String sortDirection, 
        Integer pageSize, 
        Integer pageNumber
    ) {
        try {
            List<String> whereClauses = new List<String>();
            String countQuery = 'SELECT COUNT() FROM Account';
            String query = 'SELECT Id, Name, Industry, BillingState, BillingCity, Phone, AnnualRevenue, CreatedDate FROM Account';
            
            if (String.isNotBlank(searchTerm)) {
                String escapedSearchTerm = String.escapeSingleQuotes(searchTerm.trim());
                whereClauses.add('(Name LIKE \'%' + escapedSearchTerm + '%\' OR BillingCity LIKE \'%' + escapedSearchTerm + '%\')');
            }
            
            if (String.isNotBlank(industry)) {
                String escapedIndustry = String.escapeSingleQuotes(industry.trim());
                whereClauses.add('Industry = \'' + escapedIndustry + '\'');
            }
            
            if (String.isNotBlank(state)) {
                String escapedState = String.escapeSingleQuotes(state.trim());
                whereClauses.add('BillingState LIKE \'%' + escapedState + '%\'');
            }
            
            String whereClause = '';
            if (!whereClauses.isEmpty()) {
                whereClause = ' WHERE ' + String.join(whereClauses, ' AND ');
                countQuery += whereClause;
                query += whereClause;
            }
            
            Integer totalCount = Database.countQuery(countQuery);
            
            if (String.isNotBlank(sortField) && String.isNotBlank(sortDirection)) {
                Set<String> validSortFields = new Set<String>{'Name', 'Industry', 'AnnualRevenue', 'CreatedDate'};
                Set<String> validSortDirections = new Set<String>{'ASC', 'DESC'};
                
                if (validSortFields.contains(sortField) && validSortDirections.contains(sortDirection.toUpperCase())) {
                    query += ' ORDER BY ' + sortField + ' ' + sortDirection.toUpperCase() + ' NULLS LAST';
                }
            } else {
                query += ' ORDER BY Name ASC NULLS LAST';
            }
            
            if (pageSize == null || pageSize <= 0) {
                pageSize = 10;
            }
            if (pageNumber == null || pageNumber < 1) {
                pageNumber = 1;
            }
            
            Integer offset = (pageNumber - 1) * pageSize;
            query += ' LIMIT ' + pageSize + ' OFFSET ' + offset;
            
            List<Account> accounts = Database.query(query);
            Integer totalPages = (Integer) Math.ceil((Double) totalCount / pageSize);
            
            return new SearchResult(accounts, totalCount, totalPages);
            
        } catch (Exception e) {
            throw new AuraHandledException('Error searching accounts: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static List<String> getIndustryPicklistValues() {
        try {
            List<String> industryValues = new List<String>();
            Schema.DescribeFieldResult fieldResult = Account.Industry.getDescribe();
            List<Schema.PicklistEntry> picklistValues = fieldResult.getPicklistValues();
            
            for (Schema.PicklistEntry entry : picklistValues) {
                if (entry.isActive()) {
                    industryValues.add(entry.getValue());
                }
            }
            
            return industryValues;
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving industry picklist values: ' + e.getMessage());
        }
    }
}