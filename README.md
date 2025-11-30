# Dynamic Account Search Component

A Lightning Web Component (LWC) for Salesforce that provides dynamic, real-time account searching with filtering, sorting, and pagination capabilities.

## Features

- **Real-time Search**: Search accounts by name or city with debounced input for optimal performance
- **Advanced Filtering**: Filter accounts by industry and state
- **Sortable Columns**: Sort by Account Name, Industry, Annual Revenue, and Created Date
- **Pagination**: Navigate through results with configurable page size (default: 10 records)
- **Responsive Design**: Clean, modern interface built with Lightning Design System
- **Quick Actions**: Direct navigation to account record pages from search results

## Component Structure

### Lightning Web Component
- `accountSearch.js` - Main JavaScript controller with search logic and event handling
- `accountSearch.html` - Component template with search form and data table
- `accountSearch.css` - Component styling
- `accountSearch.js-meta.xml` - Component metadata and configuration

### Apex Classes
- `AccountSearchController.cls` - Server-side controller handling SOQL queries and data retrieval
- `AccountSearchControllerTest.cls` - Unit tests for the Apex controller

## Installation

1. Clone this repository:
```bash
git clone https://github.com/mghondo/DynamicSearchComponent-.git
cd DynamicSearchComponent
```

2. Deploy to your Salesforce org using Salesforce CLI:
```bash
sfdx force:source:deploy -p force-app/main/default/
```

3. Assign the component to your Lightning App Pages, Record Pages, or Home Pages as needed.

## Usage

### Adding to Lightning Pages
1. Navigate to the Lightning App Builder
2. Drag the "Account Search" component onto your page
3. Save and activate the page

### Search Functionality
- **Text Search**: Type in the search box to find accounts by name or city
- **Industry Filter**: Select an industry from the dropdown to filter results
- **State Filter**: Enter a state code or name to filter by billing state
- **Sorting**: Click column headers to sort by that field (ascending/descending)
- **Pagination**: Use Previous/Next buttons to navigate through pages

## Technical Details

### Apex Controller Methods
- `searchAccounts()`: Main search method with dynamic SOQL query building
  - Parameters: searchTerm, industry, state, sortField, sortDirection, pageSize, pageNumber
  - Returns: SearchResult wrapper with records, totalCount, and totalPages
- `getIndustryPicklistValues()`: Retrieves active industry picklist values dynamically

### Security Features
- Uses `with sharing` keyword to enforce record-level security
- Implements proper SOQL injection prevention with `String.escapeSingleQuotes()`
- Validates sort fields and directions against whitelisted values
- Proper error handling with AuraHandledException

### Performance Optimizations
- Debounced search input (300ms delay)
- Cacheable Apex methods for improved performance
- Efficient pagination with LIMIT and OFFSET
- Optimized SOQL queries with selective filtering

## Data Table Columns

| Column | Type | Sortable | Description |
|--------|------|----------|-------------|
| Account Name | Text | Yes | The account's name |
| Industry | Text | Yes | Industry classification |
| State | Text | No | Billing state |
| City | Text | No | Billing city |
| Phone | Phone | No | Primary phone number |
| Annual Revenue | Currency | Yes | Annual revenue amount |
| Created Date | Date | Yes | Account creation date |
| Actions | Action | N/A | View record navigation |

## Requirements

- Salesforce org with Lightning Experience enabled
- API Version: 60.0
- User permissions: Read access to Account object

## Testing

Run Apex tests:
```bash
sfdx force:apex:test:run -n AccountSearchControllerTest -r human
```

## Future Enhancements

- Export search results to CSV
- Save search filters as presets
- Add more filter options (e.g., date ranges, revenue ranges)
- Bulk actions on selected records
- Advanced search with multiple field combinations

## License

This project is provided as-is for educational and demonstration purposes.

## Support

For issues or questions, please create an issue in the GitHub repository.