@isTest
public class AccountSearchControllerTest {
    
    @TestSetup
    static void setupTestData() {
        List<Account> testAccounts = new List<Account>();
        
        testAccounts.add(new Account(
            Name = 'Test Technology Corp',
            Industry = 'Technology',
            BillingState = 'CA',
            BillingCity = 'San Francisco',
            Phone = '415-555-0100',
            AnnualRevenue = 1000000
        ));
        
        testAccounts.add(new Account(
            Name = 'Test Manufacturing Inc',
            Industry = 'Manufacturing',
            BillingState = 'TX',
            BillingCity = 'Houston',
            Phone = '713-555-0200',
            AnnualRevenue = 2000000
        ));
        
        testAccounts.add(new Account(
            Name = 'Test Healthcare Solutions',
            Industry = 'Healthcare',
            BillingState = 'NY',
            BillingCity = 'New York',
            Phone = '212-555-0300',
            AnnualRevenue = 5000000
        ));
        
        testAccounts.add(new Account(
            Name = 'Test Financial Services',
            Industry = 'Financial Services',
            BillingState = 'CA',
            BillingCity = 'Los Angeles',
            Phone = '323-555-0400',
            AnnualRevenue = 3000000
        ));
        
        testAccounts.add(new Account(
            Name = 'Test Retail Group',
            Industry = 'Retail',
            BillingState = 'FL',
            BillingCity = 'Miami',
            Phone = '305-555-0500',
            AnnualRevenue = 1500000
        ));
        
        insert testAccounts;
    }
    
    @isTest
    static void testSearchAccountsWithSearchTerm() {
        Test.startTest();
        AccountSearchController.SearchResult result = AccountSearchController.searchAccounts(
            'Technology', null, null, 'Name', 'ASC', 10, 1
        );
        Test.stopTest();
        
        System.assertEquals(1, result.records.size(), 'Should find one account with Technology in name');
        System.assertEquals(1, result.totalCount, 'Total count should be 1');
        System.assertEquals(1, result.totalPages, 'Total pages should be 1');
        System.assertEquals('Test Technology Corp', result.records[0].Name, 'Should find the Technology account');
    }
    
    @isTest
    static void testSearchAccountsWithIndustryFilter() {
        Test.startTest();
        AccountSearchController.SearchResult result = AccountSearchController.searchAccounts(
            null, 'Healthcare', null, 'Name', 'ASC', 10, 1
        );
        Test.stopTest();
        
        System.assertEquals(1, result.records.size(), 'Should find one Healthcare account');
        System.assertEquals('Test Healthcare Solutions', result.records[0].Name, 'Should find the Healthcare account');
        System.assertEquals('Healthcare', result.records[0].Industry, 'Industry should match filter');
    }
    
    @isTest
    static void testSearchAccountsWithStateFilter() {
        Test.startTest();
        AccountSearchController.SearchResult result = AccountSearchController.searchAccounts(
            null, null, 'CA', 'Name', 'ASC', 10, 1
        );
        Test.stopTest();
        
        System.assertEquals(2, result.records.size(), 'Should find two CA accounts');
        System.assertEquals(2, result.totalCount, 'Total count should be 2');
        for (Account acc : result.records) {
            System.assertEquals('CA', acc.BillingState, 'All accounts should be in CA');
        }
    }
    
    @isTest
    static void testSearchAccountsWithMultipleFilters() {
        Test.startTest();
        AccountSearchController.SearchResult result = AccountSearchController.searchAccounts(
            'Test', 'Technology', 'CA', 'Name', 'ASC', 10, 1
        );
        Test.stopTest();
        
        System.assertEquals(1, result.records.size(), 'Should find one account matching all filters');
        System.assertEquals('Test Technology Corp', result.records[0].Name, 'Should find the Technology account in CA');
    }
    
    @isTest
    static void testSearchAccountsWithSortingByRevenue() {
        Test.startTest();
        AccountSearchController.SearchResult result = AccountSearchController.searchAccounts(
            null, null, null, 'AnnualRevenue', 'DESC', 10, 1
        );
        Test.stopTest();
        
        System.assertEquals(5, result.records.size(), 'Should find all accounts');
        System.assert(result.records[0].AnnualRevenue >= result.records[1].AnnualRevenue, 
                     'First account should have higher or equal revenue than second');
    }
    
    @isTest
    static void testSearchAccountsWithPagination() {
        Test.startTest();
        AccountSearchController.SearchResult page1 = AccountSearchController.searchAccounts(
            null, null, null, 'Name', 'ASC', 2, 1
        );
        AccountSearchController.SearchResult page2 = AccountSearchController.searchAccounts(
            null, null, null, 'Name', 'ASC', 2, 2
        );
        Test.stopTest();
        
        System.assertEquals(2, page1.records.size(), 'Page 1 should have 2 records');
        System.assertEquals(2, page2.records.size(), 'Page 2 should have 2 records');
        System.assertEquals(5, page1.totalCount, 'Total count should be 5');
        System.assertEquals(3, page1.totalPages, 'Should have 3 total pages');
        System.assertNotEquals(page1.records[0].Id, page2.records[0].Id, 'Pages should have different records');
    }
    
    @isTest
    static void testSearchAccountsWithNoResults() {
        Test.startTest();
        AccountSearchController.SearchResult result = AccountSearchController.searchAccounts(
            'NonexistentCompany', null, null, 'Name', 'ASC', 10, 1
        );
        Test.stopTest();
        
        System.assertEquals(0, result.records.size(), 'Should find no accounts');
        System.assertEquals(0, result.totalCount, 'Total count should be 0');
        System.assertEquals(0, result.totalPages, 'Total pages should be 0');
    }
    
    @isTest
    static void testSearchAccountsWithInvalidSortField() {
        Test.startTest();
        AccountSearchController.SearchResult result = AccountSearchController.searchAccounts(
            null, null, null, 'InvalidField', 'ASC', 10, 1
        );
        Test.stopTest();
        
        System.assertEquals(5, result.records.size(), 'Should still return results');
    }
    
    @isTest
    static void testSearchAccountsWithNullParameters() {
        Test.startTest();
        AccountSearchController.SearchResult result = AccountSearchController.searchAccounts(
            null, null, null, null, null, null, null
        );
        Test.stopTest();
        
        System.assertEquals(5, result.records.size(), 'Should return all accounts with default parameters');
        System.assertEquals(10, result.records.size() <= 10 ? result.records.size() : 10, 'Should respect default page size');
    }
    
    @isTest
    static void testSQLInjectionPrevention() {
        Test.startTest();
        try {
            AccountSearchController.SearchResult result = AccountSearchController.searchAccounts(
                'Test\'; DELETE FROM Account; --', null, null, 'Name', 'ASC', 10, 1
            );
            System.assertEquals(0, result.records.size(), 'Should not find any accounts and not cause injection');
        } catch (Exception e) {
            System.assert(false, 'Should handle injection attempts gracefully');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testGetIndustryPicklistValues() {
        Test.startTest();
        List<String> industryValues = AccountSearchController.getIndustryPicklistValues();
        Test.stopTest();
        
        System.assert(industryValues.size() > 0, 'Should return industry picklist values');
        System.assert(industryValues.contains('Technology') || industryValues.contains('Manufacturing'), 
                     'Should contain common industry values');
    }
    
    @isTest
    static void testSearchAccountsWithCitySearch() {
        Test.startTest();
        AccountSearchController.SearchResult result = AccountSearchController.searchAccounts(
            'Francisco', null, null, 'Name', 'ASC', 10, 1
        );
        Test.stopTest();
        
        System.assertEquals(1, result.records.size(), 'Should find account by city name');
        System.assertEquals('Test Technology Corp', result.records[0].Name, 'Should find the San Francisco account');
    }
    
    @isTest
    static void testSearchAccountsWithDefaultSorting() {
        Test.startTest();
        AccountSearchController.SearchResult result = AccountSearchController.searchAccounts(
            null, null, null, '', '', 10, 1
        );
        Test.stopTest();
        
        System.assertEquals(5, result.records.size(), 'Should return all accounts');
        for (Integer i = 0; i < result.records.size() - 1; i++) {
            System.assert(result.records[i].Name <= result.records[i+1].Name, 
                         'Should be sorted by Name in ascending order by default');
        }
    }
}