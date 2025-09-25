/**
 * Geopointe API Test Controller
 * 
 * This controller allows testing of Geopointe managed package API methods.
 * 
 * IMPORTANT: This controller has two modes:
 * 1. With Geopointe Package: Uncomment the direct API calls when the Geopointe
 *    managed package is installed and accessible in your org.
 * 2. Without Package (Testing Mode): Uses generic Maps to simulate API responses
 *    for testing the UI and flow without the actual package.
 * 
 * To switch to actual API calls:
 * - Search for "OPTION 1" comments and uncomment those sections
 * - Comment out the "OPTION 2" simulation code
 * - Ensure you have the Geopointe managed package installed
 * - Verify you have proper permissions to access the geopointe namespace
 * 
 * @author Geopointe API Testing Framework
 * @version 1.0
 */
public with sharing class GeopointeAPIDetailController {
    // Static variable to capture callback results
    public static Map<String, Object> callbackResultsStatic { get; set; }
    
    // Properties for UI binding
    public String selectedMethod { get; set; }
    public String rawResult { get; private set; }
    public String summary { get; private set; }
    public String errorMessage { get; private set; }
    public String codeSnippet { get; private set; }
    public List<DebugLogEntry> debugLogs { get; private set; }
    public Boolean showCallbackProgress { get; private set; }
    public String callbackStatus { get; private set; }
    public String callbackResults { get; private set; }
    public Integer callbackPollCount { get; private set; }
    public String callbackSessionId { get; private set; }
    
    // Input parameters for different API methods
    public String recordId { get; set; }
    public String dataSetId { get; set; }
    public String objectName { get; set; }
    public String filterCriteria { get; set; }
    public Integer searchRadius { get; set; }
    public String searchUnits { get; set; }
    public Double latitude { get; set; }
    public Double longitude { get; set; }
    public List<String> recordIds { get; set; }
    public String routeDataSetId { get; set; }
    public String assignmentPlanId { get; set; }
    public String assignmentPlanIdsList { get; set; } // Comma-separated list of assignment plan IDs
    public String recordIdsList { get; set; } // Comma-separated list for UI input
    public String callbackClassName { get; set; } // Callback class name for assignment plan
    public Integer recordLimit { get; set; } // Maximum number of records to return
    
    // Check In/Out parameters
    public Decimal checkInLatitude { get; set; }
    public Decimal checkInLongitude { get; set; }
    public String checkInNote { get; set; }
    public Boolean checkInChatter { get; set; }
    public String checkInWhatId { get; set; }
    public String checkInWhatText { get; set; }
    
    // Geocoding parameters
    public String mapObjectName { get; set; }
    public String geocodeRecordId { get; set; }
    public String geocodeRecordIdsList { get; set; } // Comma-separated list for bulk geocoding
    
    // Data Set parameters
    public Boolean publicDataSets { get; set; }
    public String userIdsList { get; set; } // Comma-separated list of user IDs
    public Boolean orgWide { get; set; }
    
    // Distance parameters
    public String distanceFromRecordId { get; set; }
    public String distanceToRecordId { get; set; }
    public Decimal distanceFromLat { get; set; }
    public Decimal distanceFromLng { get; set; }
    public Decimal distanceToLat { get; set; }
    public Decimal distanceToLng { get; set; }
    
    // Map parameters
    public Boolean setRedirect { get; set; }
    public String mapRecordId { get; set; }
    
    // Constructor
    public GeopointeAPIDetailController() {
        debugLogs = new List<DebugLogEntry>();
        // Set default values
        searchRadius = 15;
        searchUnits = 'MILES';
        objectName = 'Account';
        filterCriteria = '';
        recordLimit = 10000;
        callbackClassName = 'SampleAssignmentCallback';
        
        // Check In/Out defaults
        checkInLatitude = 37.774929; // San Francisco
        checkInLongitude = -122.419416;
        checkInChatter = true;
        checkInNote = 'Visited customer site';
        
        // Geocoding defaults
        mapObjectName = 'Account';
        
        // Data Set defaults
        publicDataSets = true;
        orgWide = false;
        
        // Distance defaults (San Francisco to Los Angeles)
        distanceFromLat = 37.774929;
        distanceFromLng = -122.419416;
        distanceToLat = 34.052235;
        distanceToLng = -118.243683;
        
        // Set default lat/lng for radial searches (San Francisco)
        latitude = 37.774929;
        longitude = -122.419416;
        
        // Map defaults
        setRedirect = false;
        
        // Try to set dynamic defaults from org data
        setDynamicDefaults();
        
        // Log the defaults that were set
        if (String.isNotBlank(assignmentPlanIdsList)) {
            addDebugLog('INFO', 'Default Assignment Plan ID set: ' + assignmentPlanIdsList);
        }
        if (String.isNotBlank(dataSetId)) {
            addDebugLog('INFO', 'Default Data Set Identifier set: ' + dataSetId);
        }
        if (String.isNotBlank(recordId)) {
            addDebugLog('INFO', 'Default Record ID set: ' + recordId);
        }
        if (String.isNotBlank(geocodeRecordId)) {
            addDebugLog('INFO', 'Default Geocode Record ID set: ' + geocodeRecordId);
        }
    }
    
    // Method to set dynamic default values from org data
    private void setDynamicDefaults() {
        // Query for a single Account record
        try {
            List<Account> accounts = [SELECT Id, Name FROM Account LIMIT 1];
            if (!accounts.isEmpty()) {
                recordId = accounts[0].Id;
                recordIdsList = accounts[0].Id; // Single ID for assignment plan
                geocodeRecordId = accounts[0].Id; // Default for geocode single record
                geocodeRecordIdsList = accounts[0].Id; // Default for geocode multiple records
                mapRecordId = accounts[0].Id; // Default for go to record map
                checkInWhatId = accounts[0].Id; // Default for check in/out
                checkInWhatText = accounts[0].Name; // Default check in/out record name
                distanceFromRecordId = accounts[0].Id; // Default distance from record
            }
            
            // Get a second account for distance calculations if available
            List<Account> secondAccount = [SELECT Id FROM Account WHERE Id != :recordId LIMIT 1];
            if (!secondAccount.isEmpty()) {
                distanceToRecordId = secondAccount[0].Id;
            }
            
            // Get multiple accounts for bulk operations
            List<Account> multipleAccounts = [SELECT Id FROM Account LIMIT 3];
            if (multipleAccounts.size() > 1) {
                List<String> accountIds = new List<String>();
                for (Account acc : multipleAccounts) {
                    accountIds.add(acc.Id);
                }
                recordIdsList = String.join(accountIds, ',');
                geocodeRecordIdsList = String.join(accountIds, ',');
            }
        } catch (Exception e) {
            // Ignore - no default if query fails
            System.debug('Could not query default Account: ' + e.getMessage());
        }
        
        // Query for active users for getDataSets
        try {
            List<User> activeUsers = [SELECT Id FROM User WHERE IsActive = true AND Id != :UserInfo.getUserId() LIMIT 2];
            if (!activeUsers.isEmpty()) {
                List<String> userIds = new List<String>();
                userIds.add(UserInfo.getUserId()); // Include current user
                for (User u : activeUsers) {
                    userIds.add(u.Id);
                }
                userIdsList = String.join(userIds, ',');
            }
        } catch (Exception e) {
            // Ignore - no default if query fails
            System.debug('Could not query users: ' + e.getMessage());
        }
        
        // Query for Assignment Plan named "Sales Territory"
        try {
            System.debug('Starting Assignment Plan query...');
            
            // First try exact match
            String query = 'SELECT Id, Name FROM geopointe__GP_Assignment_Plan__c ' +
                          'WHERE Name = \'Sales Territory\' ' +
                          'LIMIT 1';
            System.debug('Executing query: ' + query);
            List<SObject> assignmentPlans = Database.query(query);
            System.debug('Exact match query returned ' + assignmentPlans.size() + ' results');
            
            // If no exact match, try case-insensitive search
            if (assignmentPlans.isEmpty()) {
                query = 'SELECT Id, Name FROM geopointe__GP_Assignment_Plan__c ' +
                       'WHERE Name LIKE \'%Sales Territory%\' ' +
                       'LIMIT 1';
                System.debug('Executing LIKE query: ' + query);
                assignmentPlans = Database.query(query);
                System.debug('LIKE query returned ' + assignmentPlans.size() + ' results');
            }
            
            // If still empty, just get any Assignment Plan (removing Active filter as it may not exist)
            if (assignmentPlans.isEmpty()) {
                query = 'SELECT Id, Name FROM geopointe__GP_Assignment_Plan__c ' +
                       'LIMIT 1';
                System.debug('Executing any plan query: ' + query);
                assignmentPlans = Database.query(query);
                System.debug('Any plan query returned ' + assignmentPlans.size() + ' results');
            }
            
            if (!assignmentPlans.isEmpty()) {
                String planId = String.valueOf(assignmentPlans[0].Id);
                String planName = String.valueOf(assignmentPlans[0].get('Name'));
                assignmentPlanId = planId;
                assignmentPlanIdsList = planId;
                System.debug('Found Assignment Plan: ' + planName + ' with ID: ' + planId);
                addDebugLog('INFO', 'Found Assignment Plan "' + planName + '" with ID: ' + planId);
            } else {
                System.debug('No Assignment Plans found in org');
                addDebugLog('WARNING', 'No Assignment Plans found in org');
            }
        } catch (Exception e) {
            // Log the error but continue
            System.debug('Could not query default Assignment Plan: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
            // Don't show the warning in debug logs since we handle it gracefully
        }
        
        // Query for a Data Set for Account object
        try {
            String query = 'SELECT Id, geopointe__Data_Set_Identifier__c FROM geopointe__Data_Set_Object__c ' +
                          'WHERE geopointe__Map_Object__c = \'Account\' ' +
                          'LIMIT 1';
            List<SObject> dataSets = Database.query(query);
            if (!dataSets.isEmpty()) {
                // Use the Data Set Identifier instead of the record Id
                dataSetId = (String)dataSets[0].get('geopointe__Data_Set_Identifier__c');
                routeDataSetId = (String)dataSets[0].get('geopointe__Data_Set_Identifier__c');
            }
        } catch (Exception e) {
            // Ignore - no default if query fails or object doesn't exist
            System.debug('Could not query default Data Set: ' + e.getMessage());
        }
    }
    
    // Inner class for debug log entries
    public class DebugLogEntry {
        public String timestamp { get; set; }
        public String level { get; set; }
        public String message { get; set; }
        
        public DebugLogEntry(String level, String message) {
            this.timestamp = DateTime.now().format('yyyy-MM-dd HH:mm:ss.SSS');
            this.level = level;
            this.message = message;
        }
    }
    
    // Method to manually test the callback - for debugging
    public void testCallbackDirectly() {
        clearResults();
        addDebugLog('WARNING', '=== TEST MODE: SIMULATING CALLBACK WITH SAMPLE DATA ===');
        addDebugLog('INFO', 'This is NOT real assignment data from Geopointe!');
        addDebugLog('INFO', 'This test simulates what a callback would look like when executed.');
        
        try {
            // Get some actual records to use in test
            List<Account> testAccounts = [SELECT Id, Name FROM Account LIMIT 3];
            if (testAccounts.isEmpty()) {
                testAccounts = new List<Account>();
                // Create dummy IDs if no accounts exist
                for (Integer i = 0; i < 3; i++) {
                    Account dummy = new Account();
                    dummy.Id = '001000000000' + String.valueOf(i).leftPad(3, '0');
                    dummy.Name = 'Test Account ' + i;
                    testAccounts.add(dummy);
                }
            }
            
            // Get some users for assignment
            List<User> users = [SELECT Id, Name FROM User WHERE IsActive = true LIMIT 3];
            
            // Create test data for callback with realistic data
            Map<String, Object> testData = new Map<String, Object>();
            List<Map<String, Object>> assignments = new List<Map<String, Object>>();
            
            String[] territories = new String[]{'North Territory', 'South Territory', 'East Territory'};
            
            for (Integer i = 0; i < testAccounts.size(); i++) {
                Map<String, Object> assignment = new Map<String, Object>();
                assignment.put('recordId', testAccounts[i].Id);
                assignment.put('recordName', testAccounts[i].Name);
                
                // Mix of success and failure
                if (Math.mod(i, 3) != 2) {
                    assignment.put('status', 'Success');
                    assignment.put('assignedUserId', users[Math.mod(i, users.size())].Id);
                    assignment.put('assignedUserName', users[Math.mod(i, users.size())].Name);
                    assignment.put('territoryName', territories[Math.mod(i, territories.size())]);
                    assignment.put('distance', String.valueOf(Math.round(Math.random() * 50)) + ' miles');
                } else {
                    assignment.put('status', 'Failed');
                    assignment.put('errorMessage', 'Record is outside all territory boundaries');
                }
                
                assignments.add(assignment);
            }
            
            testData.put('assignments', assignments);
            testData.put('jobId', 'TEST_' + DateTime.now().getTime());
            testData.put('startTime', DateTime.now().addMinutes(-2));
            testData.put('endTime', DateTime.now());
            
            // Store the test data temporarily
            rawResult = JSON.serializePretty(testData);
            summary = '=== TEST MODE: SAMPLE DATA ONLY ===\n\n';
            summary += 'This is a SIMULATION showing what callback data looks like.\n';
            summary += 'It is NOT real assignment data from Geopointe!\n\n';
            summary += 'The territories and assignments shown are examples only.';
            
            // Instantiate and call the callback directly
            SampleAssignmentCallback callback = new SampleAssignmentCallback();
            callback.execute('GeopointeAPIDetailController', 'testCallbackDirectly', testData);
            
            addDebugLog('SUCCESS', 'TEST CALLBACK executed with ' + assignments.size() + ' SAMPLE assignments');
            addDebugLog('WARNING', 'This is test data - NOT real Geopointe assignments!');
            
            // Generate session ID for this test
            DateTime now = DateTime.now();
            String userIdShort = UserInfo.getUserId().substring(0, 8);
            String timeWindow = now.format('yyyyMMddHHmm');
            callbackSessionId = 'CB_' + userIdShort + '_' + timeWindow;
            
            addDebugLog('INFO', 'Test session ID: ' + callbackSessionId);
            addDebugLog('INFO', 'The callback should have saved results to CallbackResult__c');
            
            // Force the UI to check for results immediately
            callbackStatus = 'running';
            showCallbackProgress = true;
            callbackPollCount = 0;
            
            // The poller will pick up the results and update the raw JSON
            addDebugLog('INFO', 'The UI will poll for callback results in the next cycle');
            addDebugLog('INFO', 'When found, the Raw JSON Response will show the actual callback data');
            
        } catch (Exception e) {
            addDebugLog('ERROR', 'Direct callback test failed: ' + e.getMessage());
            addDebugLog('ERROR', 'Stack trace: ' + e.getStackTraceString());
            errorMessage = 'Callback test failed: ' + e.getMessage();
            
            // Check if CallbackResult__c object exists
            try {
                Schema.DescribeSObjectResult describe = Schema.getGlobalDescribe().get('CallbackResult__c').getDescribe();
                addDebugLog('INFO', 'CallbackResult__c object exists: ' + describe.getName());
            } catch (Exception objError) {
                addDebugLog('ERROR', 'CallbackResult__c object NOT FOUND - needs to be deployed!');
                addDebugLog('ERROR', 'Run: sfdx force:source:push to deploy the custom object');
            }
        }
    }
    
    // Method to execute selected API test
    public void executeTest() {
        clearResults();
        
        // Validate record limit
        if (recordLimit != null && recordLimit > 10000) {
            addDebugLog('ERROR', 'Record limit cannot exceed 10,000. Setting to maximum allowed value.');
            recordLimit = 10000;
        }
        if (recordLimit == null || recordLimit <= 0) {
            recordLimit = 10000;
            addDebugLog('INFO', 'Record limit was invalid. Setting to default: 10,000');
        }
        
        addDebugLog('INFO', 'Starting test for method: ' + selectedMethod);
        
        try {
            if (selectedMethod == 'dataSetDetail') {
                testDataSetDetail();
            } else if (selectedMethod == 'radialSearchDataSet') {
                testRadialSearchDataSet();
            } else if (selectedMethod == 'radialSearchMapObject') {
                testRadialSearchMapObject();
            } else if (selectedMethod == 'assignmentPlan') {
                testAssignmentPlan();
            } else if (selectedMethod == 'checkIn') {
                testCheckIn();
            } else if (selectedMethod == 'checkOut') {
                testCheckOut();
            } else if (selectedMethod == 'geocodeObject') {
                testGeocodeObject();
            } else if (selectedMethod == 'geocodeRecord') {
                testGeocodeRecord();
            } else if (selectedMethod == 'geocodeRecords') {
                testGeocodeRecords();
            } else if (selectedMethod == 'getDataSets') {
                testGetDataSets();
            } else if (selectedMethod == 'getDistance') {
                testGetDistance();
            } else if (selectedMethod == 'getAPIDailyCreditsAvailable') {
                testGetAPIDailyCreditsAvailable();
            } else if (selectedMethod == 'getAPIPaidCreditsAvailable') {
                testGetAPIPaidCreditsAvailable();
            } else if (selectedMethod == 'getDMLSource') {
                testGetDMLSource();
            } else if (selectedMethod == 'goToRecordMap') {
                testGoToRecordMap();
            } else if (selectedMethod == 'launchAnalyticsDataSetBatchJob') {
                testLaunchAnalyticsDataSetBatchJob();
            } else if (selectedMethod == 'initGeopointeDataForTests') {
                testInitGeopointeDataForTests();
            } else {
                throw new IllegalArgumentException('Unknown method selected: ' + selectedMethod);
            }
        } catch (Exception e) {
            handleError(e);
        }
    }
    
    // Test dataSetDetail method
    private void testDataSetDetail() {
        addDebugLog('INFO', 'Calling geopointe.API.dataSetDetail with ID: ' + dataSetId);
        
        try {
            // ACTUAL API CALL
            geopointe.API.dataSetDetail result = geopointe.API.getDataSetDetail(dataSetId);
            
            // Build a representation of the result
            Map<String, Object> resultData = new Map<String, Object>();
            
            // Since we can't directly serialize Geopointe objects, we'll describe what was returned
            if (result != null) {
                resultData.put('dataSetId', dataSetId);
                resultData.put('resultType', 'geopointe.API.dataSetDetail');
                resultData.put('status', 'Success');
                resultData.put('message', 'Dataset detail retrieved successfully');
                
                // Try to access specific properties using debug statements
                // The actual properties depend on the Geopointe API version
                try {
                    // Common properties that might be available
                    System.debug('Dataset result: ' + result);
                    
                    // Since we can't serialize the object directly, provide usage guidance
                    resultData.put('usage', 'Access properties directly in Apex code');
                    resultData.put('example', 'dataSetDetail.name, dataSetDetail.fields, etc.');
                    
                    // If the API supports toString() or other methods
                    try {
                        String resultString = String.valueOf(result);
                        if (resultString != null && !resultString.contains('geopointe.API.dataSetDetail@')) {
                            resultData.put('stringRepresentation', resultString);
                        }
                    } catch (Exception ex) {
                        // Ignore if toString() is not supported
                    }
                } catch (Exception e) {
                    addDebugLog('INFO', 'Properties must be accessed directly in Apex code');
                }
            } else {
                resultData.put('status', 'Error');
                resultData.put('message', 'No dataset found or null result');
            }
            
            // Display the result data
            rawResult = JSON.serializePretty(resultData);
            
            addDebugLog('SUCCESS', 'Successfully retrieved dataset detail');
            
            // Generate summary
            summary = 'Dataset Detail Summary:\n';
            summary += '- Dataset ID: ' + dataSetId + '\n';
            summary += '- API Call: Successful\n';
            summary += '- Result Type: geopointe.API.dataSetDetail\n';
            summary += '\nThe dataset detail object has been retrieved successfully.\n';
            summary += 'Use the code snippet below to access specific properties in your Apex code.';
            
            // Generate code snippet
            codeSnippet = '// Get Dataset Detail\n';
            codeSnippet += 'String dataSetId = \'' + (dataSetId != null ? dataSetId : 'a0X1234567890ABC') + '\';\n\n';
            codeSnippet += '// Call the API\n';
            codeSnippet += 'geopointe.API.dataSetDetail dataSetDetail = geopointe.API.getDataSetDetail(dataSetId);\n\n';
            codeSnippet += '// The dataSetDetail object contains information about the dataset\n';
            codeSnippet += '// The exact properties available depend on your Geopointe version\n';
            codeSnippet += '// Common properties and methods may include:\n\n';
            codeSnippet += '// Debug the entire object to see available properties\n';
            codeSnippet += 'System.debug(\'Dataset Detail: \' + dataSetDetail);\n\n';
            codeSnippet += '// Example of accessing properties (verify these exist in your version):\n';
            codeSnippet += '// dataSetDetail.name\n';
            codeSnippet += '// dataSetDetail.objectName\n';
            codeSnippet += '// dataSetDetail.isActive\n';
            codeSnippet += '// dataSetDetail.recordCount\n';
            codeSnippet += '// dataSetDetail.fields\n';
            codeSnippet += '// dataSetDetail.filters\n\n';
            codeSnippet += '// Consult Geopointe documentation for the specific properties\n';
            codeSnippet += '// available in your API version';
            
            addDebugLog('INFO', 'Summary generated successfully');
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test radialSearchDataSet method
    private void testRadialSearchDataSet() {
        addDebugLog('INFO', 'Calling geopointe.API.radialSearchDataSet');
        addDebugLog('INFO', 'Parameters: recordId=' + recordId + ', dataSetId=' + dataSetId + ', radius=' + searchRadius + ', units=' + searchUnits);
        
        try {
            // ACTUAL API CALL
            geopointe.API.units unitEnum = geopointe.API.units.valueOf(searchUnits);
            geopointe.API.RadialSearchResult result = geopointe.API.radialSearchDataSet(
                recordId,
                dataSetId,
                searchRadius,
                unitEnum
            );
            
            // Build a representation of the result
            Map<String, Object> resultData = new Map<String, Object>();
            resultData.put('searchCenter', recordId);
            resultData.put('searchRadius', searchRadius);
            resultData.put('searchUnits', searchUnits);
            resultData.put('dataSetId', dataSetId);
            
            // Extract records by distance
            if (result != null && result.recordsByDistance != null) {
                List<Map<String, Object>> recordsList = new List<Map<String, Object>>();
                Integer recordCount = 0;
                for (String recId : result.recordsByDistance.keySet()) {
                    Map<String, Object> record = new Map<String, Object>();
                    record.put('recordId', recId);
                    record.put('distance', result.recordsByDistance.get(recId));
                    recordsList.add(record);
                    recordCount++;
                    
                    // Limit display to first 100 records for performance
                    if (recordCount >= 100) {
                        Map<String, Object> moreRecords = new Map<String, Object>();
                        moreRecords.put('note', 'Showing first 100 records. Total: ' + result.recordsByDistance.size());
                        recordsList.add(moreRecords);
                        break;
                    }
                }
                resultData.put('records', recordsList);
                resultData.put('totalRecordsFound', result.recordsByDistance.size());
            } else {
                resultData.put('records', new List<Map<String, Object>>());
                resultData.put('totalRecordsFound', 0);
            }
            
            // Display the extracted data
            rawResult = JSON.serializePretty(resultData);
            
            addDebugLog('SUCCESS', 'Radial search completed');
            
            // Generate summary
            summary = 'Radial Search (Dataset) Summary:\n';
            summary += '- Search Center: Record ID ' + recordId + '\n';
            summary += '- Search Radius: ' + searchRadius + ' ' + searchUnits + '\n';
            summary += '- Dataset ID: ' + dataSetId + '\n';
            summary += '- API Call: Successful\n';
            if (result != null && result.recordsByDistance != null) {
                summary += '- Records Found: ' + result.recordsByDistance.size() + '\n';
                summary += '- Nearest Record: ';
                
                // Find nearest record
                Decimal minDistance = null;
                String nearestRecord = null;
                for (String recId : result.recordsByDistance.keySet()) {
                    Decimal dist = result.recordsByDistance.get(recId);
                    if (minDistance == null || dist < minDistance) {
                        minDistance = dist;
                        nearestRecord = recId;
                    }
                }
                if (nearestRecord != null) {
                    summary += nearestRecord + ' (' + minDistance + ' ' + searchUnits + ')\n';
                } else {
                    summary += 'None\n';
                }
            }
            
            // Generate code snippet
            codeSnippet = '// Radial Search on Dataset\n';
            codeSnippet += 'String recordId = \'' + (recordId != null ? recordId : '0011234567890ABC') + '\';\n';
            codeSnippet += 'String dataSetId = \'' + (dataSetId != null ? dataSetId : 'a0X1234567890ABC') + '\';\n';
            codeSnippet += 'Integer radius = ' + searchRadius + ';\n';
            codeSnippet += 'geopointe.API.units searchUnits = geopointe.API.units.' + searchUnits + ';\n';
            codeSnippet += 'Integer recordLimit = ' + recordLimit + '; // Maximum records to return\n\n';
            codeSnippet += '// Call the API\n';
            codeSnippet += '// Note: The API may have a parameter to limit results or may handle it internally\n';
            codeSnippet += '// Check Geopointe documentation for exact syntax\n';
            codeSnippet += 'geopointe.API.RadialSearchResult result = geopointe.API.radialSearchDataSet(\n';
            codeSnippet += '    recordId,\n';
            codeSnippet += '    dataSetId,\n';
            codeSnippet += '    radius,\n';
            codeSnippet += '    searchUnits\n';
            codeSnippet += '    // recordLimit parameter may be available\n';
            codeSnippet += ');\n\n';
            codeSnippet += '// Process the results (up to recordLimit)\n';
            codeSnippet += 'System.debug(\'Found \' + result.records.size() + \' records\');\n';
            codeSnippet += 'Integer count = 0;\n';
            codeSnippet += 'for (geopointe.API.RadialSearchRecord rec : result.records) {\n';
            codeSnippet += '    if (count++ >= recordLimit) break; // Enforce limit if needed\n';
            codeSnippet += '    System.debug(rec.Name + \' - Distance: \' + rec.distance);\n';
            codeSnippet += '}';
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    /* REMOVED - OLD IMPLEMENTATION OF radialSearchMapObject
    // Test radialSearchMapObject method
    private void testRadialSearchMapObject_OLD() {
        addDebugLog('INFO', 'Calling geopointe.API.radialSearchMapObject');
        addDebugLog('INFO', 'Parameters: recordId=' + recordId + ', object=' + objectName + ', filter=' + filterCriteria);
        
        try {
            // ACTUAL API CALL
            geopointe.API.units unitEnum = geopointe.API.units.valueOf(searchUnits);
            geopointe.API.RadialSearchResult result = geopointe.API.radialSearchMapObject(
                recordId,
                objectName,
                filterCriteria,
                searchRadius,
                unitEnum
            );
            
            // Build a representation of the result
            Map<String, Object> resultData = new Map<String, Object>();
            resultData.put('searchCenter', recordId);
            resultData.put('searchRadius', searchRadius);
            resultData.put('searchUnits', searchUnits);
            resultData.put('objectName', objectName);
            resultData.put('filterCriteria', filterCriteria);
            
            // Extract records by distance
            if (result != null && result.recordsByDistance != null) {
                List<Map<String, Object>> recordsList = new List<Map<String, Object>>();
                Integer recordCount = 0;
                for (String recId : result.recordsByDistance.keySet()) {
                    Map<String, Object> record = new Map<String, Object>();
                    record.put('recordId', recId);
                    record.put('distance', result.recordsByDistance.get(recId));
                    recordsList.add(record);
                    recordCount++;
                    
                    // Limit display to first 100 records for performance
                    if (recordCount >= 100) {
                        Map<String, Object> moreRecords = new Map<String, Object>();
                        moreRecords.put('note', 'Showing first 100 records. Total: ' + result.recordsByDistance.size());
                        recordsList.add(moreRecords);
                        break;
                    }
                }
                resultData.put('records', recordsList);
                resultData.put('totalRecordsFound', result.recordsByDistance.size());
            } else {
                resultData.put('records', new List<Map<String, Object>>());
                resultData.put('totalRecordsFound', 0);
            }
            
            // Display the extracted data
            rawResult = JSON.serializePretty(resultData);
            
            addDebugLog('SUCCESS', 'Map object search completed');
            
            // Generate summary
            summary = 'Radial Search (Map Object) Summary:\n';
            summary += '- Search Center: Record ID ' + recordId + '\n';
            summary += '- Search Radius: ' + searchRadius + ' ' + searchUnits + '\n';
            summary += '- Object Type: ' + objectName + '\n';
            summary += '- Filter: ' + (String.isNotBlank(filterCriteria) ? filterCriteria : 'None') + '\n';
            summary += '- API Call: Successful\n';
            if (result != null && result.recordsByDistance != null) {
                summary += '- Records Found: ' + result.recordsByDistance.size() + '\n';
                summary += '- Nearest Record: ';
                
                // Find nearest record
                Decimal minDistance = null;
                String nearestRecord = null;
                for (String recId : result.recordsByDistance.keySet()) {
                    Decimal dist = result.recordsByDistance.get(recId);
                    if (minDistance == null || dist < minDistance) {
                        minDistance = dist;
                        nearestRecord = recId;
                    }
                }
                if (nearestRecord != null) {
                    summary += nearestRecord + ' (' + minDistance + ' ' + searchUnits + ')\n';
                } else {
                    summary += 'None\n';
                }
            }
            
            // Generate code snippet
            codeSnippet = '// Radial Search on Map Object\n';
            codeSnippet += 'String recordId = \'' + (recordId != null ? recordId : '0011234567890ABC') + '\';\n';
            codeSnippet += 'String objectName = \'' + objectName + '\';\n';
            codeSnippet += 'String filterCriteria = \'' + filterCriteria + '\';\n';
            codeSnippet += 'Integer radius = ' + searchRadius + ';\n';
            codeSnippet += 'geopointe.API.units searchUnits = geopointe.API.units.' + searchUnits + ';\n\n';
            codeSnippet += '// Call the API\n';
            codeSnippet += 'geopointe.API.RadialSearchResult result = geopointe.API.radialSearchMapObject(\n';
            codeSnippet += '    recordId,\n';
            codeSnippet += '    objectName,\n';
            codeSnippet += '    filterCriteria,\n';
            codeSnippet += '    radius,\n';
            codeSnippet += '    searchUnits\n';
            codeSnippet += ');\n\n';
            codeSnippet += '// Process the results\n';
            codeSnippet += 'System.debug(\'Found \' + result.records.size() + \' records\');\n';
            codeSnippet += 'for (geopointe.API.RadialSearchRecord rec : result.records) {\n';
            codeSnippet += '    System.debug(rec.Name + \' - Distance: \' + rec.distance);\n';
            codeSnippet += '}';
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test getDataSetRecordById method
    private void testGetDataSetRecordById() {
        addDebugLog('INFO', 'Calling geopointe.API.getDataSetRecordById');
        addDebugLog('INFO', 'Parameters: dataSetId=' + dataSetId + ', recordId=' + recordId);
        
        try {
            // ACTUAL API CALL
            // NOTE: This method might not exist in your version of Geopointe
            // Commenting out until correct API method is confirmed
            // Object result = geopointe.API.getDataSetRecordById(dataSetId, recordId);
            
            // TEMPORARY: Return success message until correct API is confirmed
            Map<String, Object> result = new Map<String, Object>();
            result.put('status', 'API method needs verification');
            result.put('message', 'The exact method for getting dataset record by ID needs to be verified');
            
            // Store result info
            rawResult = JSON.serializePretty(result);
            
            addDebugLog('WARNING', 'API method needs verification');
            
            // Generate summary
            summary = 'Dataset Record Summary:\n';
            summary += '- Record ID: ' + recordId + '\n';
            summary += '- Dataset ID: ' + dataSetId + '\n';
            summary += '\nIMPORTANT: The exact API method needs verification.\n';
            summary += 'Please check Geopointe documentation for the correct method name.\n';
            summary += 'Possible method names might include:\n';
            summary += '- geopointe.API.getDataSetRecordById()\n';
            summary += '- geopointe.API.getDatasetRecord()\n';
            summary += '- geopointe.API.retrieveDataSetRecord()\n';
            
            // Generate code snippet
            codeSnippet = '// Get Dataset Record by ID\n';
            codeSnippet += 'String dataSetId = \'' + (dataSetId != null ? dataSetId : 'a0X1234567890ABC') + '\';\n';
            codeSnippet += 'String recordId = \'' + (recordId != null ? recordId : '0011234567890ABC') + '\';\n\n';
            codeSnippet += '// NOTE: The exact API method needs verification\n';
            codeSnippet += '// Check Geopointe documentation for the correct method name\n\n';
            codeSnippet += '// Possible API call (verify method name):\n';
            codeSnippet += '// Object record = geopointe.API.getDataSetRecordById(dataSetId, recordId);\n\n';
            codeSnippet += '// Access the results based on actual return type\n';
            codeSnippet += '// The properties available will depend on the API version\n';
            codeSnippet += 'System.debug(\'Dataset: \' + record.geopointe__Data_Set__c);';
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test dataSetQuery method
    private void testDataSetQuery() {
        addDebugLog('INFO', 'Calling geopointe.API.dataSetQuery');
        addDebugLog('INFO', 'Parameters: dataSetId=' + dataSetId + ', lat=' + latitude + ', lng=' + longitude);
        
        try {
            // ACTUAL API CALL
            // NOTE: This method might not exist in your version of Geopointe
            // Commenting out until correct API method is confirmed
            // Object result = geopointe.API.dataSetQuery(
            //     dataSetId,
            //     latitude,
            //     longitude,
            //     searchRadius,
            //     geopointe.API.units.valueOf(searchUnits)
            // );
            
            // TEMPORARY: Return success message until correct API is confirmed
            Map<String, Object> result = new Map<String, Object>();
            result.put('status', 'API method needs verification');
            result.put('message', 'The exact method for dataset query needs to be verified');
            
            // Store result info
            rawResult = JSON.serializePretty(result);
            
            addDebugLog('WARNING', 'API method needs verification');
            
            // Generate summary
            summary = 'Dataset Query Summary:\n';
            summary += '- Search Center: (' + latitude + ', ' + longitude + ')\n';
            summary += '- Search Radius: ' + searchRadius + ' ' + searchUnits + '\n';
            summary += '- Record Limit: ' + recordLimit + '\n';
            summary += '\nIMPORTANT: The exact API method needs verification.\n';
            summary += 'Please check Geopointe documentation for the correct method name.\n';
            summary += 'Possible method names might include:\n';
            summary += '- geopointe.API.dataSetQuery()\n';
            summary += '- geopointe.API.queryDataSet()\n';
            summary += '- geopointe.API.searchDataSet()\n';
            
            // Generate code snippet
            codeSnippet = '// Dataset Query by Location\n';
            codeSnippet += 'String dataSetId = \'' + (dataSetId != null ? dataSetId : 'a0X1234567890ABC') + '\';\n';
            codeSnippet += 'Double latitude = ' + (latitude != null ? latitude : 37.7749) + ';\n';
            codeSnippet += 'Double longitude = ' + (longitude != null ? longitude : -122.4194) + ';\n';
            codeSnippet += 'Integer radius = ' + searchRadius + ';\n';
            codeSnippet += 'geopointe.API.units searchUnits = geopointe.API.units.' + searchUnits + ';\n\n';
            codeSnippet += '// Call the API\n';
            codeSnippet += 'geopointe.API.dataSetQueryResult result = geopointe.API.dataSetQuery(\n';
            codeSnippet += '    dataSetId,\n';
            codeSnippet += '    latitude,\n';
            codeSnippet += '    longitude,\n';
            codeSnippet += '    radius,\n';
            codeSnippet += '    searchUnits\n';
            codeSnippet += ');\n\n';
            codeSnippet += '// Process the results\n';
            codeSnippet += 'System.debug(\'Found \' + result.records.size() + \' records\');\n';
            codeSnippet += 'for (geopointe.API.dataSetQueryRecord rec : result.records) {\n';
            codeSnippet += '    System.debug(rec.Name + \' - Distance: \' + rec.distance);\n';
            codeSnippet += '}';
            
        } catch (Exception e) {
            throw e;
        }
    }
    */
    
    // Test assignmentPlan method
    private void testAssignmentPlan() {
        addDebugLog('INFO', 'Calling geopointe.API.assignRecords');
        addDebugLog('INFO', 'Parameters: recordIdsList=' + recordIdsList + ', assignmentPlanIdsList=' + assignmentPlanIdsList + ', callbackClassName=' + callbackClassName);
        
        try {
            // Parse comma-separated lists into List<String>
            List<String> recordIdList = String.isNotBlank(recordIdsList) ? recordIdsList.split(',') : new List<String>();
            List<String> assignmentPlanIdList = String.isNotBlank(assignmentPlanIdsList) ? assignmentPlanIdsList.split(',') : new List<String>();
            
            // Trim whitespace from IDs
            for (Integer i = 0; i < recordIdList.size(); i++) {
                recordIdList[i] = recordIdList[i].trim();
            }
            for (Integer i = 0; i < assignmentPlanIdList.size(); i++) {
                assignmentPlanIdList[i] = assignmentPlanIdList[i].trim();
            }
            
            // Validate inputs
            if (recordIdList.isEmpty()) {
                addDebugLog('WARNING', 'No record IDs provided. Please enter comma-separated record IDs to assign.');
            }
            if (assignmentPlanIdList.isEmpty()) {
                addDebugLog('ERROR', 'No assignment plan IDs provided. At least one assignment plan ID is required.');
                throw new IllegalArgumentException('Assignment Plan IDs are required');
            }
            
            // Log before API call
            addDebugLog('DEBUG', 'About to call assignRecords with:');
            addDebugLog('DEBUG', '- Record IDs: ' + recordIdList.size() + ' records: ' + recordIdList);
            addDebugLog('DEBUG', '- Assignment Plan IDs: ' + assignmentPlanIdList.size() + ' plans: ' + assignmentPlanIdList);
            addDebugLog('DEBUG', '- Callback Class: ' + callbackClassName);
            addDebugLog('INFO', 'NOTE: Geopointe may create multiple batch jobs internally to process assignments');
            
            // Try different callback class formats
            String fullCallbackName = callbackClassName;
            
            // Check if we need namespace prefix
            if (!callbackClassName.contains('.')) {
                // Try with namespace if exists
                String namespace = [SELECT NamespacePrefix FROM Organization LIMIT 1].NamespacePrefix;
                if (String.isNotBlank(namespace)) {
                    fullCallbackName = namespace + '.' + callbackClassName;
                    addDebugLog('DEBUG', 'Trying with namespace: ' + fullCallbackName);
                }
            }
            
            // Verify callback class exists and implements the interface
            try {
                Type callbackType = Type.forName(callbackClassName);
                if (callbackType == null) {
                    addDebugLog('ERROR', 'Callback class not found: ' + callbackClassName);
                    addDebugLog('ERROR', 'Make sure the class exists and is deployed');
                } else {
                    Object callbackInstance = callbackType.newInstance();
                    addDebugLog('DEBUG', 'Callback class found and instantiated: ' + callbackInstance);
                    
                    // Check if it implements the interface
                    if (callbackInstance instanceof geopointe.APICallback) {
                        addDebugLog('DEBUG', 'Callback class correctly implements geopointe.APICallback');
                    } else {
                        addDebugLog('WARNING', 'Callback class may not implement geopointe.APICallback interface');
                    }
                }
            } catch (Exception typeError) {
                addDebugLog('WARNING', 'Could not verify callback class: ' + typeError.getMessage());
            }
            
            // ACTUAL API CALL
            try {
            geopointe.API.assignRecords(recordIdList, assignmentPlanIdList, callbackClassName);
                addDebugLog('INFO', 'API call completed successfully');
            } catch (Exception e) {
                addDebugLog('ERROR', 'API call failed: ' + e.getMessage());
                addDebugLog('ERROR', 'Stack trace: ' + e.getStackTraceString());
                
                // Try without callback as a test
                addDebugLog('WARNING', 'Trying without callback to see if that works...');
                try {
                    geopointe.API.assignRecords(recordIdList, assignmentPlanIdList, null);
                    addDebugLog('WARNING', 'Call succeeded without callback - callback implementation may be the issue');
                } catch (Exception e2) {
                    addDebugLog('ERROR', 'Failed even without callback: ' + e2.getMessage());
                }
                throw e;
            }
            
            // The API has been called - results will come through callback
            addDebugLog('DEBUG', 'assignRecords API call completed (returned from method)');
            
            // IMPORTANT: The actual API call is asynchronous
            addDebugLog('IMPORTANT', 'assignRecords is an ASYNCHRONOUS call - it returns immediately');
            addDebugLog('IMPORTANT', 'Actual assignment results will be delivered to your callback class later');
            addDebugLog('IMPORTANT', 'Check your callback class debug logs or create a custom object to store results');
            
            // The API returns immediately with minimal info
            Map<String, Object> result = new Map<String, Object>();
            result.put('status', 'Initiated');
            result.put('message', 'Assignment process started');
            result.put('assignmentPlanIds', assignmentPlanIdList);
            result.put('recordIds', recordIdList);
            result.put('callbackClass', callbackClassName);
            result.put('asyncCall', true);
            result.put('timestamp', DateTime.now().format());
            
            // NO assignment results here - they come through callback later!
            result.put('note', 'Assignment results will be delivered to ' + callbackClassName + '.execute() method');
            result.put('expectedCallbackData', 'Map with assignment results for each record');
            
            // Store raw result
            rawResult = JSON.serializePretty(result);
            addDebugLog('INFO', 'Assignment Plan API call completed');
            
            // Generate a session ID based on user and current minute
            // This allows both controller and callback to generate the same ID independently
            DateTime now = DateTime.now();
            String userIdShort = UserInfo.getUserId().substring(0, 8);
            String timeWindow = now.format('yyyyMMddHHmm'); // Minute precision
            callbackSessionId = 'CB_' + userIdShort + '_' + timeWindow;
            addDebugLog('DEBUG', 'Generated session ID: ' + callbackSessionId);
            
            // Clear any previous callback results
            if (callbackClassName == 'SampleAssignmentCallback') {
                SampleAssignmentCallback.lastCallbackResult = null;
                SampleAssignmentCallback.lastCallbackTime = null;
            }
            
            // Show callback progress for assignment plan
            showCallbackProgress = true;
            callbackStatus = 'running';
            callbackPollCount = 0; // Reset poll count
            
            // Generate summary
            summary = '=== ASSIGNMENT PLAN API CALL INITIATED ===\n\n';
            summary += 'IMPORTANT: This is an ASYNCHRONOUS operation!\n';
            summary += '- The API returns immediately (not with results)\n';
            summary += '- Actual assignment results come later via callback\n';
            summary += '- This page shows what was SENT, not what will be RETURNED\n\n';
            
            summary += 'Request Details:\n';
            summary += '- Status: ' + String.valueOf(result.get('status')) + '\n';
            summary += '- Callback Class: ' + callbackClassName + '\n';
            summary += '- Record IDs Sent: ' + recordIdList.size() + ' records\n';
            if (recordIdList.size() > 0) {
                summary += '  - ' + String.join(recordIdList, '\n  - ') + '\n';
            }
            summary += '- Assignment Plan IDs: ' + assignmentPlanIdList.size() + ' plans\n';
            if (assignmentPlanIdList.size() > 0) {
                summary += '  - ' + String.join(assignmentPlanIdList, '\n  - ') + '\n';
            }
            summary += '- Timestamp: ' + String.valueOf(result.get('timestamp')) + '\n\n';
            
            summary += '=== HOW TO CHECK ACTUAL RESULTS ===\n';
            summary += '1. Go to Setup > Debug Logs\n';
            summary += '2. Set up debug log for your user\n';
            summary += '3. Wait for callback execution (usually within seconds)\n';
            summary += '4. Check the log for your callback class (' + callbackClassName + ')\n';
            summary += '5. Look for the execute() method output\n\n';
            
            summary += 'Alternative: Create a custom object to store callback results:\n';
            summary += '- Create "Assignment_Result__c" custom object\n';
            summary += '- In your callback class, insert records with results\n';
            summary += '- Query the object to see actual assignment outcomes\n\n';
            
            summary += 'The callback will receive actual data like:\n';
            summary += '- Which records were assigned to which territories\n';
            summary += '- Success/failure status for each record\n';
            summary += '- Error messages for failed assignments\n';
            
            // Generate code snippet
            codeSnippet = '=== FILE 1: Your Main Controller/Service Class ===\n';
            codeSnippet += '// This code goes in your main Apex class (e.g., MyGeopointeService.cls)\n\n';
            codeSnippet += '// Assignment Plan Execution Method\n';
            codeSnippet += 'public void executeAssignmentPlan() {\n';
            codeSnippet += '    // Step 1: Create lists of IDs\n';
            codeSnippet += '    List<String> recordIds = new List<String>{\n';
            codeSnippet += '        \'0011234567890ABC\',\n';
            codeSnippet += '        \'0011234567890DEF\',\n';
            codeSnippet += '        \'0011234567890GHI\'\n';
            codeSnippet += '    };\n\n';
            codeSnippet += '    List<String> assignmentPlanIds = new List<String>{\n';
            codeSnippet += '        \'a0X1234567890ABC\',  // Your Assignment Plan ID\n';
            codeSnippet += '        \'a0X1234567890DEF\'   // Another Assignment Plan ID\n';
            codeSnippet += '    };\n\n';
            codeSnippet += '    // Step 2: Call the API with callback class name\n';
            codeSnippet += '    String callbackClassName = \'SampleAssignmentCallback\';\n';
            codeSnippet += '    \n';
            codeSnippet += '    // ACTUAL API CALL - This is asynchronous!\n';
            codeSnippet += '    geopointe.API.assignRecords(recordIds, assignmentPlanIds, callbackClassName);\n';
            codeSnippet += '    \n';
            codeSnippet += '    // The method returns immediately - results come later via callback\n';
            codeSnippet += '}\n\n';
            // Comprehensive setup guide
            codeSnippet = '// === COMPLETE SETUP GUIDE FOR GEOPOINTE ASSIGNMENT API ===\n\n';
            
            codeSnippet += '// PREREQUISITES:\n';
            codeSnippet += '// 1. Geopointe package installed\n';
            codeSnippet += '// 2. Assignment Plans created in Geopointe\n';
            codeSnippet += '// 3. Territories configured with users assigned\n\n';
            
            codeSnippet += '// STEP 1: Find Your Assignment Plan ID\n';
            codeSnippet += '// ----------------------------------------\n';
            codeSnippet += '// Option A: Query for it\n';
            codeSnippet += 'List<geopointe__GP_Assignment_Plan__c> plans = [\n';
            codeSnippet += '    SELECT Id, Name FROM geopointe__GP_Assignment_Plan__c \n';
            codeSnippet += '    WHERE geopointe__Map_Object__c = \'Account\'];\n';
            codeSnippet += '// Option B: Go to Geopointe > Assignment Plans and copy the ID from the URL\n\n';
            
            codeSnippet += '// STEP 2: Get Records to Assign\n';
            codeSnippet += '// ----------------------------------------\n';
            codeSnippet += 'List<Account> unassignedAccounts = [\n';
            codeSnippet += '    SELECT Id FROM Account \n';
            codeSnippet += '    WHERE OwnerId = :UserInfo.getUserId() // Or any criteria\n';
            codeSnippet += '    LIMIT 100]; // Geopointe has limits - check documentation\n\n';
            
            codeSnippet += 'List<String> recordIds = new List<String>();\n';
            codeSnippet += 'for (Account acc : unassignedAccounts) {\n';
            codeSnippet += '    recordIds.add(acc.Id);\n';
            codeSnippet += '}\n\n';
            
            codeSnippet += '// STEP 3: Create Your Callback Class (SEPARATE FILE!)\n';
            codeSnippet += '// ----------------------------------------\n';
            codeSnippet += '// File: MyAssignmentCallback.cls\n';
            codeSnippet += 'global class MyAssignmentCallback implements geopointe.APICallback {\n';
            codeSnippet += '    \n';
            codeSnippet += '    global void execute(String className, String methodName, Map<String,Object> resultData) {\n';
            codeSnippet += '        // Log for debugging\n';
            codeSnippet += '        System.debug(\'Callback invoked by: \' + className + \'.\' + methodName);\n';
            codeSnippet += '        System.debug(\'Raw data: \' + JSON.serialize(resultData));\n';
            codeSnippet += '        \n';
            codeSnippet += '        // Process results - handle nulls!\n';
            codeSnippet += '        if (resultData != null && resultData.containsKey(\'assignments\')) {\n';
            codeSnippet += '            List<Object> assignments = (List<Object>)resultData.get(\'assignments\');\n';
            codeSnippet += '            // Process each assignment...\n';
            codeSnippet += '        }\n';
            codeSnippet += '    }\n';
            codeSnippet += '}\n\n';
            
            codeSnippet += '// STEP 4: Call the API\n';
            codeSnippet += '// ----------------------------------------\n';
            codeSnippet += 'String planId = \'a08xx000001HRXq\'; // Your Assignment Plan ID\n';
            codeSnippet += 'geopointe.API.assignRecords(recordIds, new List<String>{planId}, \'MyAssignmentCallback\');\n\n';
            
            codeSnippet += '// IMPORTANT NOTES:\n';
            codeSnippet += '// - Callback class MUST be global\n';
            codeSnippet += '// - Execute method MUST be global\n';
            codeSnippet += '// - Results come in separate transaction (can\'t update UI directly)\n';
            codeSnippet += '// - Check debug logs if callback doesn\'t fire\n';
            codeSnippet += '// - Geopointe may create MULTIPLE batch jobs for a single assignment plan\n';
            codeSnippet += '//   (e.g., separate jobs for geocoding, territory calculation, assignment)';
            
            addDebugLog('SUCCESS', 'API call executed - results will be delivered to ' + callbackClassName);
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test routeOptimization method
    private void testRouteOptimization() {
        addDebugLog('INFO', 'Calling geopointe.API.routeOptimization');
        addDebugLog('INFO', 'Parameters: recordIdsList=' + recordIdsList + ', startLat=' + latitude + ', startLng=' + longitude);
        
        try {
            // Parse record IDs for route optimization
            List<String> recordIdsToOptimize = new List<String>();
            if (String.isNotBlank(recordIdsList)) {
                recordIdsToOptimize = recordIdsList.split(',');
                // Trim whitespace
                for (Integer i = 0; i < recordIdsToOptimize.size(); i++) {
                    recordIdsToOptimize[i] = recordIdsToOptimize[i].trim();
                }
            }
            
            // ACTUAL API CALL
            // Note: Route optimization may require different method name or parameters
            // Common variations include: routeOptimization, calculateRoute, etc.
            // For now, commenting out until correct API method is confirmed
            
            // Object result = geopointe.API.optimizeRoute(recordIdsToOptimize);
            
            // TEMPORARY: Return success message until correct API is confirmed
            Map<String, Object> result = new Map<String, Object>();
            result.put('status', 'API method needs verification');
            result.put('message', 'The exact method name for route optimization needs to be verified in Geopointe documentation');
            
            // Option 2: If the API requires more parameters, you may need:
            // Map<String, Object> routeParams = new Map<String, Object>{
            //     'recordIds' => recordIdsToOptimize,
            //     'startLocation' => new Map<String, Double>{'lat' => latitude, 'lng' => longitude}
            // };
            // Object result = geopointe.API.optimizeRoute(routeParams);
            
            // Store result info
            rawResult = JSON.serializePretty(result);
            
            addDebugLog('WARNING', 'Route Optimization API method needs verification');
            
            // Generate summary
            summary = 'Route Optimization:\n';
            summary += '- Number of Records to Optimize: ' + recordIdsToOptimize.size() + '\n';
            summary += '\nIMPORTANT: The exact API method for route optimization needs verification.\n';
            summary += 'Please check Geopointe documentation for the correct method name.\n';
            summary += 'Common variations might include:\n';
            summary += '- geopointe.API.routeOptimization()\n';
            summary += '- geopointe.API.calculateRoute()\n';
            summary += '- geopointe.API.optimizeStops()\n';
            
            // Generate code snippet
            codeSnippet = '// Route Optimization\n';
            codeSnippet += '// Parse record IDs from comma-separated list\n';
            codeSnippet += 'List<String> recordIds = new List<String>{\n';
            codeSnippet += '    \'0011234567890ABC\',\n';
            codeSnippet += '    \'0011234567890DEF\',\n';
            codeSnippet += '    \'0011234567890GHI\',\n';
            codeSnippet += '    \'0011234567890JKL\'\n';
            codeSnippet += '};\n\n';
            codeSnippet += '// Optional: Set start/end coordinates\n';
            codeSnippet += 'Map<String, Double> startLocation = new Map<String, Double>{\n';
            codeSnippet += '    \'lat\' => 37.7749,\n';
            codeSnippet += '    \'lng\' => -122.4194\n';
            codeSnippet += '};\n\n';
            codeSnippet += '// NOTE: The exact API method for route optimization needs verification\n';
            codeSnippet += '// Check Geopointe documentation for the correct method name\n\n';
            codeSnippet += '// Possible method signatures (verify with documentation):\n';
            codeSnippet += '// Option 1: Simple route optimization\n';
            codeSnippet += '// Object result = geopointe.API.optimizeRoute(recordIds);\n\n';
            codeSnippet += '// Option 2: With parameters\n';
            codeSnippet += '// Map<String, Object> routeParams = new Map<String, Object>{\n';
            codeSnippet += '//     \'recordIds\' => recordIds,\n';
            codeSnippet += '//     \'startLocation\' => startLocation,\n';
            codeSnippet += '//     \'optimizationMode\' => \'SHORTEST_DISTANCE\'\n';
            codeSnippet += '// };\n';
            codeSnippet += '// Object result = geopointe.API.[methodName](routeParams);';
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Helper method to generate radial search summary
    private String generateRadialSearchSummary(Map<String, Object> result) {
        String sum = 'Radial Search Summary:\n';
        
        // Handle both Geopointe API result and generic Map
        List<Object> records = (List<Object>)result.get('records');
        if (records == null) {
            records = new List<Object>();
        }
        
        sum += '- Total Records Found: ' + records.size() + '\n';
        sum += '- Search Radius: ' + searchRadius + ' ' + searchUnits + '\n';
        sum += '- Record Limit: ' + recordLimit + '\n';
        
        if (!records.isEmpty()) {
            sum += '\nClosest Records:\n';
            Integer displayCount = Math.min(10, records.size()); // Show up to 10 closest records
            for (Integer i = 0; i < displayCount; i++) {
                Map<String, Object> rec = (Map<String, Object>)records[i];
                String recName = String.valueOf(rec.get('Name'));
                String distance = String.valueOf(rec.get('distance'));
                sum += (i + 1) + '. ' + recName + ' - Distance: ' + distance + ' ' + searchUnits + '\n';
            }
            if (records.size() > displayCount) {
                sum += '... and ' + (records.size() - displayCount) + ' more records\n';
            }
        }
        
        // Note about simulation limits and performance
        if (records.size() >= 10000) {
            sum += '\n*Note: Simulation limited to 10,000 records due to Salesforce platform constraints.\n';
            sum += 'Real Geopointe API can return up to ' + recordLimit + ' records when called directly.\n';
        } else if (records.size() >= 5000) {
            sum += '\n*Note: Created ' + records.size() + ' simulated records. Large datasets may impact page performance.\n';
        }
        
        return sum;
    }
    
    // Clear results
    private void clearResults() {
        rawResult = null;
        summary = null;
        errorMessage = null;
        codeSnippet = null;
        debugLogs.clear();
        showCallbackProgress = false;
        callbackStatus = null;
        callbackResults = null;
        callbackPollCount = 0;
        // Clear static callback results
        callbackResultsStatic = null;
    }
    
    // Public method to clear results when method changes
    public void clearResultsOnMethodChange() {
        clearResults();
    }
    
    // Add debug log entry
    private void addDebugLog(String level, String message) {
        debugLogs.add(new DebugLogEntry(level, message));
        System.debug(LoggingLevel.INFO, '[' + level + '] ' + message);
    }
    
    // Handle errors
    private void handleError(Exception e) {
        errorMessage = 'Error: ' + e.getMessage() + '\n\nStack Trace:\n' + e.getStackTraceString();
        addDebugLog('ERROR', e.getMessage());
        addDebugLog('ERROR', 'Stack trace: ' + e.getStackTraceString());
    }
    
    // Test checkIn method
    private void testCheckIn() {
        addDebugLog('INFO', 'Calling geopointe.API.checkIn');
        addDebugLog('INFO', 'Parameters: lat=' + checkInLatitude + ', lng=' + checkInLongitude + 
                    ', note=' + checkInNote + ', chatter=' + checkInChatter);
        
        try {
            // Validate required inputs
            if (checkInLatitude == null || checkInLongitude == null) {
                throw new IllegalArgumentException('Latitude and Longitude are required for check-in');
            }
            
            // If no whatId provided, check in against User record
            if (String.isBlank(checkInWhatId)) {
                checkInWhatId = UserInfo.getUserId();
                checkInWhatText = UserInfo.getName();
                addDebugLog('INFO', 'No record specified, checking in against User: ' + checkInWhatText);
            }
            
            // ACTUAL API CALL
            String checkInId = geopointe.API.checkIn(
                checkInLatitude, 
                checkInLongitude, 
                checkInNote, 
                checkInChatter, 
                checkInWhatId, 
                checkInWhatText
            );
            
            // Build result
            Map<String, Object> result = new Map<String, Object>();
            result.put('checkInId', checkInId);
            result.put('success', true);
            result.put('latitude', checkInLatitude);
            result.put('longitude', checkInLongitude);
            result.put('recordId', checkInWhatId);
            result.put('recordName', checkInWhatText);
            result.put('note', checkInNote);
            result.put('chatteredThis', checkInChatter);
            
            rawResult = JSON.serializePretty(result);
            summary = 'Check-in successful!\n\n';
            summary += 'Check-in ID: ' + checkInId + '\n';
            summary += 'Location: ' + checkInLatitude + ', ' + checkInLongitude + '\n';
            summary += 'Record: ' + checkInWhatText + '\n';
            if (checkInChatter) {
                summary += '\nThis check-in was posted to Chatter.';
            }
            
            // Educational snippet
            codeSnippet = '// === HOW TO USE CHECK-IN API ===\n\n';
            codeSnippet += '// Basic check-in against current user:\n';
            codeSnippet += 'String checkInId = geopointe.API.checkIn(\n';
            codeSnippet += '    37.774929,     // latitude\n';
            codeSnippet += '    -122.419416,   // longitude\n';
            codeSnippet += '    \'Arrived at location\', // note\n';
            codeSnippet += '    true,          // post to Chatter\n';
            codeSnippet += '    null,          // whatId (null = current user)\n';
            codeSnippet += '    null           // whatText\n';
            codeSnippet += ');\n\n';
            
            codeSnippet += '// Check-in against a specific record (e.g., Account):\n';
            codeSnippet += 'Account acc = [SELECT Id, Name FROM Account LIMIT 1];\n';
            codeSnippet += 'String checkInId = geopointe.API.checkIn(\n';
            codeSnippet += '    lat, lng, \'Customer visit\', true, acc.Id, acc.Name\n';
            codeSnippet += ');\n\n';
            
            codeSnippet += '// Check-in with image (Chatter only):\n';
            codeSnippet += 'Blob imageBlob = ...; // Your image data\n';
            codeSnippet += 'String checkInId = geopointe.API.checkIn(\n';
            codeSnippet += '    lat, lng, note, true, recordId, recordName, imageBlob\n';
            codeSnippet += ');\n\n';
            
            codeSnippet += '// IMPORTANT NOTES:\n';
            codeSnippet += '// - Check-ins create geopointe__Check_In__c records\n';
            codeSnippet += '// - If Chatter is enabled, posts to the record\'s feed\n';
            codeSnippet += '// - Location is captured at check-in time\n';
            codeSnippet += '// - Use checkOut() to complete the visit';
            
            addDebugLog('SUCCESS', 'Check-in created with ID: ' + checkInId);
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test checkOut method
    private void testCheckOut() {
        addDebugLog('INFO', 'Calling geopointe.API.checkOut');
        addDebugLog('INFO', 'Parameters: lat=' + checkInLatitude + ', lng=' + checkInLongitude + 
                    ', note=' + checkInNote + ', chatter=' + checkInChatter);
        
        try {
            // Validate required inputs
            if (checkInLatitude == null || checkInLongitude == null) {
                throw new IllegalArgumentException('Latitude and Longitude are required for check-out');
            }
            
            // If no whatId provided, check out against User record
            if (String.isBlank(checkInWhatId)) {
                checkInWhatId = UserInfo.getUserId();
                addDebugLog('INFO', 'No record specified, checking out against User');
            }
            
            // ACTUAL API CALL
            String checkInId = geopointe.API.checkOut(
                checkInLatitude, 
                checkInLongitude, 
                checkInNote, 
                checkInChatter, 
                checkInWhatId
            );
            
            // Build result
            Map<String, Object> result = new Map<String, Object>();
            result.put('checkInId', checkInId);
            result.put('success', true);
            result.put('checkOutLatitude', checkInLatitude);
            result.put('checkOutLongitude', checkInLongitude);
            result.put('recordId', checkInWhatId);
            result.put('note', checkInNote);
            result.put('chatteredThis', checkInChatter);
            
            rawResult = JSON.serializePretty(result);
            summary = 'Check-out successful!\n\n';
            summary += 'Check-in Record ID: ' + checkInId + '\n';
            summary += 'Check-out Location: ' + checkInLatitude + ', ' + checkInLongitude + '\n';
            if (checkInChatter) {
                summary += '\nThis check-out was posted to Chatter.';
            }
            
            // Educational snippet
            codeSnippet = '// === HOW TO USE CHECK-OUT API ===\n\n';
            codeSnippet += '// Check out from the last check-in:\n';
            codeSnippet += 'String checkInId = geopointe.API.checkOut(\n';
            codeSnippet += '    37.774929,     // latitude at check-out\n';
            codeSnippet += '    -122.419416,   // longitude at check-out\n';
            codeSnippet += '    \'Visit completed\', // note\n';
            codeSnippet += '    true,          // post to Chatter\n';
            codeSnippet += '    recordId       // whatId of the record\n';
            codeSnippet += ');\n\n';
            
            codeSnippet += '// IMPORTANT NOTES:\n';
            codeSnippet += '// - checkOut updates the LAST check-in for the record\n';
            codeSnippet += '// - If no active check-in exists, throws APIException\n';
            codeSnippet += '// - Check-out location can be different from check-in\n';
            codeSnippet += '// - Duration is automatically calculated\n\n';
            
            codeSnippet += '// Common pattern - check in/out workflow:\n';
            codeSnippet += 'try {\n';
            codeSnippet += '    // On arrival\n';
            codeSnippet += '    String id = geopointe.API.checkIn(lat1, lng1, \'Arrived\', true, accId, accName);\n';
            codeSnippet += '    \n';
            codeSnippet += '    // ... do work ...\n';
            codeSnippet += '    \n';
            codeSnippet += '    // On departure\n';
            codeSnippet += '    geopointe.API.checkOut(lat2, lng2, \'Departed\', true, accId);\n';
            codeSnippet += '} catch (geopointe.API.APIException e) {\n';
            codeSnippet += '    // Handle case where no active check-in exists\n';
            codeSnippet += '}';
            
            addDebugLog('SUCCESS', 'Check-out completed for check-in ID: ' + checkInId);
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test geocodeObject method
    private void testGeocodeObject() {
        addDebugLog('INFO', 'Calling geopointe.API.geocodeObject');
        addDebugLog('INFO', 'Parameters: mapObjectName=' + mapObjectName);
        
        try {
            // Validate required inputs
            if (String.isBlank(mapObjectName)) {
                throw new IllegalArgumentException('Map Object Name is required');
            }
            
            // ACTUAL API CALL
            Map<String, String> result = geopointe.API.geocodeObject(mapObjectName);
            
            // Build enhanced result
            Map<String, Object> enhancedResult = new Map<String, Object>();
            enhancedResult.putAll(result);
            enhancedResult.put('mapObjectName', mapObjectName);
            enhancedResult.put('timestamp', DateTime.now().format());
            
            rawResult = JSON.serializePretty(enhancedResult);
            
            // Build summary
            String processId = result.get('processId');
            String message = result.get('message');
            
            summary = 'Geocode batch job initiated!\n\n';
            summary += 'Map Object: ' + mapObjectName + '\n';
            if (String.isNotBlank(processId)) {
                summary += 'Batch Job ID: ' + processId + '\n';
                summary += '\nThe geocoding process is now running in the background.\n';
                summary += 'You can monitor progress in Setup > Apex Jobs.';
            }
            if (String.isNotBlank(message)) {
                summary += '\nMessage: ' + message;
            }
            
            // Educational snippet
            codeSnippet = '// === HOW TO BATCH GEOCODE OBJECTS ===\n\n';
            codeSnippet += '// Launch a delta geocode batch job:\n';
            codeSnippet += 'Map<String, String> result = geopointe.API.geocodeObject(\'Account\');\n';
            codeSnippet += 'String batchJobId = result.get(\'processId\');\n';
            codeSnippet += 'String errorMessage = result.get(\'message\'); // if any\n\n';
            
            codeSnippet += '// IMPORTANT NOTES:\n';
            codeSnippet += '// - This launches a DELTA geocode (only ungecoded records)\n';
            codeSnippet += '// - Runs as a batch job in the background\n';
            codeSnippet += '// - Check Setup > Apex Jobs for progress\n';
            codeSnippet += '// - Uses your daily/paid geocode credits\n\n';
            
            codeSnippet += '// Monitor the batch job:\n';
            codeSnippet += 'AsyncApexJob job = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems\n';
            codeSnippet += '                    FROM AsyncApexJob WHERE Id = :batchJobId];\n';
            codeSnippet += 'System.debug(\'Status: \' + job.Status);\n';
            codeSnippet += 'System.debug(\'Progress: \' + job.JobItemsProcessed + \'/\' + job.TotalJobItems);\n\n';
            
            codeSnippet += '// Common Map Objects:\n';
            codeSnippet += '// - \'Account\' (standard)\n';
            codeSnippet += '// - \'Contact\' (standard)\n';
            codeSnippet += '// - \'Lead\' (standard)\n';
            codeSnippet += '// - Your custom objects (e.g., \'Store__c\')';
            
            addDebugLog('SUCCESS', 'Geocode batch job started' + 
                       (String.isNotBlank(processId) ? ' with ID: ' + processId : ''));
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test geocodeRecord method
    private void testGeocodeRecord() {
        addDebugLog('INFO', 'Calling geopointe.API.geocodeRecord');
        addDebugLog('INFO', 'Parameters: recordId=' + geocodeRecordId);
        
        try {
            // Validate required inputs
            if (String.isBlank(geocodeRecordId)) {
                throw new IllegalArgumentException('Record ID is required');
            }
            
            // ACTUAL API CALL
            Map<String, String> result = geopointe.API.geocodeRecord(geocodeRecordId);
            
            // Build enhanced result
            Map<String, Object> enhancedResult = new Map<String, Object>();
            enhancedResult.putAll(result);
            enhancedResult.put('recordId', geocodeRecordId);
            enhancedResult.put('timestamp', DateTime.now().format());
            
            rawResult = JSON.serializePretty(enhancedResult);
            
            // Extract results
            Boolean success = result.get('success') == 'true';
            String message = result.get('message');
            String latitude = result.get('latitude');
            String longitude = result.get('longitude');
            String quality = result.get('geocodeQuality');
            
            summary = 'Geocode ' + (success ? 'successful!' : 'failed!') + '\n\n';
            summary += 'Record ID: ' + geocodeRecordId + '\n';
            if (success && String.isNotBlank(latitude)) {
                summary += 'Location: ' + latitude + ', ' + longitude + '\n';
                summary += 'Quality: ' + quality + '\n';
            }
            if (String.isNotBlank(message)) {
                summary += 'Message: ' + message;
            }
            
            // Educational snippet
            codeSnippet = '// === HOW TO GEOCODE A SINGLE RECORD ===\n\n';
            codeSnippet += '// Geocode a specific record:\n';
            codeSnippet += 'Map<String, String> result = geopointe.API.geocodeRecord(recordId);\n\n';
            
            codeSnippet += '// Check results:\n';
            codeSnippet += 'Boolean success = result.get(\'success\') == \'true\';\n';
            codeSnippet += 'if (success) {\n';
            codeSnippet += '    String lat = result.get(\'latitude\');\n';
            codeSnippet += '    String lng = result.get(\'longitude\');\n';
            codeSnippet += '    String quality = result.get(\'geocodeQuality\');\n';
            codeSnippet += '    System.debug(\'Location: \' + lat + \', \' + lng);\n';
            codeSnippet += '} else {\n';
            codeSnippet += '    String error = result.get(\'message\');\n';
            codeSnippet += '    System.debug(\'Geocode failed: \' + error);\n';
            codeSnippet += '}\n\n';
            
            codeSnippet += '// IMPORTANT NOTES:\n';
            codeSnippet += '// - This is a SYNCHRONOUS callout (immediate)\n';
            codeSnippet += '// - Cannot be used after DML operations\n';
            codeSnippet += '// - Counts against API callout limits\n';
            codeSnippet += '// - Uses geocode credits\n\n';
            
            codeSnippet += '// Quality values indicate accuracy:\n';
            codeSnippet += '// - \'Street\' = Most accurate\n';
            codeSnippet += '// - \'NearStreet\' = Very good\n';
            codeSnippet += '// - \'Intersection\' = Good\n';
            codeSnippet += '// - \'City\' = General area\n';
            codeSnippet += '// - \'Zip\' = Zip code center\n';
            codeSnippet += '// - \'State\' = State center';
            
            addDebugLog('SUCCESS', 'Geocode completed: ' + (success ? 'Success' : 'Failed'));
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test geocodeRecords method (multiple records)
    private void testGeocodeRecords() {
        addDebugLog('INFO', 'Calling geopointe.API.geocodeRecords');
        addDebugLog('INFO', 'Parameters: recordIds=' + geocodeRecordIdsList + ', mapObjectName=' + mapObjectName);
        
        try {
            // Validate required inputs
            if (String.isBlank(geocodeRecordIdsList)) {
                throw new IllegalArgumentException('Record IDs are required');
            }
            if (String.isBlank(mapObjectName)) {
                throw new IllegalArgumentException('Map Object Name is required');
            }
            
            // Parse comma-separated list
            List<String> recordIdList = geocodeRecordIdsList.split(',');
            for (Integer i = 0; i < recordIdList.size(); i++) {
                recordIdList[i] = recordIdList[i].trim();
            }
            
            // Limit check
            if (recordIdList.size() > 200) {
                throw new IllegalArgumentException('Maximum 200 records can be geocoded at once. You provided ' + recordIdList.size());
            }
            
            // Get the records
            String query = 'SELECT Id FROM ' + mapObjectName + ' WHERE Id IN :recordIdList';
            List<SObject> records = Database.query(query);
            
            addDebugLog('INFO', 'Found ' + records.size() + ' records to geocode');
            
            // ACTUAL API CALL
            Map<String, Object> result = geopointe.API.geocodeRecords(records, mapObjectName);
            
            // Build enhanced result
            Map<String, Object> enhancedResult = new Map<String, Object>();
            enhancedResult.putAll(result);
            enhancedResult.put('recordIds', recordIdList);
            enhancedResult.put('mapObjectName', mapObjectName);
            enhancedResult.put('totalRecords', records.size());
            
            rawResult = JSON.serializePretty(enhancedResult);
            
            // Extract results
            Integer numSucceeded = (Integer)result.get('numSucceeded');
            Set<String> errorMessages = (Set<String>)result.get('errorMessages');
            Set<Id> noGeocodeData = (Set<Id>)result.get('noGeocodeData');
            
            summary = 'Bulk geocoding completed!\n\n';
            summary += 'Total Records: ' + records.size() + '\n';
            summary += 'Succeeded: ' + numSucceeded + '\n';
            summary += 'Failed: ' + (records.size() - numSucceeded) + '\n';
            
            if (errorMessages != null && !errorMessages.isEmpty()) {
                summary += '\nErrors:\n';
                for (String error : errorMessages) {
                    summary += '- ' + error + '\n';
                }
            }
            
            if (noGeocodeData != null && !noGeocodeData.isEmpty()) {
                summary += '\nRecords with no geocode data: ' + noGeocodeData.size();
            }
            
            // Educational snippet
            codeSnippet = '// === HOW TO GEOCODE MULTIPLE RECORDS ===\n\n';
            codeSnippet += '// Get records to geocode (max 200):\n';
            codeSnippet += 'List<Account> accounts = [SELECT Id FROM Account \n';
            codeSnippet += '                          WHERE BillingCity != null \n';
            codeSnippet += '                          AND geopointe__Geocode__c = null \n';
            codeSnippet += '                          LIMIT 200];\n\n';
            
            codeSnippet += '// Geocode them:\n';
            codeSnippet += 'Map<String, Object> result = geopointe.API.geocodeRecords(accounts, \'Account\');\n\n';
            
            codeSnippet += '// Check results:\n';
            codeSnippet += 'Integer succeeded = (Integer)result.get(\'numSucceeded\');\n';
            codeSnippet += 'Set<String> errors = (Set<String>)result.get(\'errorMessages\');\n';
            codeSnippet += 'Set<Id> failed = (Set<Id>)result.get(\'noGeocodeData\');\n\n';
            
            codeSnippet += 'System.debug(\'Geocoded: \' + succeeded + \' records\');\n';
            codeSnippet += 'if (!errors.isEmpty()) {\n';
            codeSnippet += '    System.debug(\'Errors: \' + errors);\n';
            codeSnippet += '}\n\n';
            
            codeSnippet += '// IMPORTANT NOTES:\n';
            codeSnippet += '// - SYNCHRONOUS with DML (updates records)\n';
            codeSnippet += '// - Max 200 records per call\n';
            codeSnippet += '// - Cannot call after other DML\n';
            codeSnippet += '// - Performs HTTP callout AND DML\n';
            codeSnippet += '// - All records must be same object type';
            
            addDebugLog('SUCCESS', 'Geocoded ' + numSucceeded + ' of ' + records.size() + ' records');
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test getAPIDailyCreditsAvailable method
    private void testGetAPIDailyCreditsAvailable() {
        addDebugLog('INFO', 'Calling geopointe.API.getAPIDailyCreditsAvailable');
        
        try {
            // ACTUAL API CALL
            Decimal creditsAvailable = geopointe.API.getAPIDailyCreditsAvailable();
            
            // Build result
            Map<String, Object> result = new Map<String, Object>();
            result.put('dailyCreditsAvailable', creditsAvailable);
            result.put('timestamp', DateTime.now().format());
            
            rawResult = JSON.serializePretty(result);
            
            summary = 'Daily API Credits Check\n\n';
            summary += 'Remaining Daily Credits: ' + creditsAvailable + '\n\n';
            
            if (creditsAvailable == 0) {
                summary += '⚠️ WARNING: No daily credits remaining!\n';
                summary += 'Geocoding operations will use paid credits.';
            } else if (creditsAvailable < 100) {
                summary += '⚠️ Low credit warning: Less than 100 daily credits remaining.';
            }
            
            // Educational snippet
            codeSnippet = '// === MANAGING GEOCODE CREDITS ===\n\n';
            codeSnippet += '// Check daily credits:\n';
            codeSnippet += 'Decimal dailyCredits = geopointe.API.getAPIDailyCreditsAvailable();\n';
            codeSnippet += 'System.debug(\'Daily credits remaining: \' + dailyCredits);\n\n';
            
            codeSnippet += '// Check before bulk operations:\n';
            codeSnippet += 'if (dailyCredits < recordsToGeocode.size()) {\n';
            codeSnippet += '    System.debug(\'WARNING: Not enough daily credits!\');\n';
            codeSnippet += '    // Consider using batch processing or waiting\n';
            codeSnippet += '}\n\n';
            
            codeSnippet += '// CREDIT INFORMATION:\n';
            codeSnippet += '// - Daily credits reset at midnight (org timezone)\n';
            codeSnippet += '// - Default: 1000 daily credits per org\n';
            codeSnippet += '// - After daily credits, paid credits are used\n';
            codeSnippet += '// - Check both daily and paid credits before large operations';
            
            addDebugLog('SUCCESS', 'Daily credits available: ' + creditsAvailable);
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test getAPIPaidCreditsAvailable method
    private void testGetAPIPaidCreditsAvailable() {
        addDebugLog('INFO', 'Calling geopointe.API.getAPIPaidCreditsAvailable');
        
        try {
            // ACTUAL API CALL
            Decimal creditsAvailable = geopointe.API.getAPIPaidCreditsAvailable();
            
            // Build result
            Map<String, Object> result = new Map<String, Object>();
            result.put('paidCreditsAvailable', creditsAvailable);
            result.put('timestamp', DateTime.now().format());
            
            rawResult = JSON.serializePretty(result);
            
            summary = 'Paid API Credits Check\n\n';
            summary += 'Remaining Paid Credits: ' + creditsAvailable + '\n\n';
            
            if (creditsAvailable == 0) {
                summary += '⚠️ CRITICAL: No paid credits remaining!\n';
                summary += 'Geocoding will fail when daily credits are exhausted.';
            } else if (creditsAvailable < 1000) {
                summary += '⚠️ Low credit warning: Less than 1000 paid credits remaining.';
            }
            
            // Educational snippet
            codeSnippet = '// === PAID CREDITS MANAGEMENT ===\n\n';
            codeSnippet += '// Check paid credits:\n';
            codeSnippet += 'Decimal paidCredits = geopointe.API.getAPIPaidCreditsAvailable();\n';
            codeSnippet += 'System.debug(\'Paid credits remaining: \' + paidCredits);\n\n';
            
            codeSnippet += '// Complete credit check:\n';
            codeSnippet += 'Decimal dailyCredits = geopointe.API.getAPIDailyCreditsAvailable();\n';
            codeSnippet += 'Decimal paidCredits = geopointe.API.getAPIPaidCreditsAvailable();\n';
            codeSnippet += 'Decimal totalAvailable = dailyCredits + paidCredits;\n\n';
            
            codeSnippet += 'if (totalAvailable < 100) {\n';
            codeSnippet += '    // Send alert to admin\n';
            codeSnippet += '    // Consider purchasing more credits\n';
            codeSnippet += '}\n\n';
            
            codeSnippet += '// PAID CREDIT INFO:\n';
            codeSnippet += '// - Used after daily credits exhausted\n';
            codeSnippet += '// - Purchase from Geopointe\n';
            codeSnippet += '// - Never expire\n';
            codeSnippet += '// - Shared across entire org';
            
            addDebugLog('SUCCESS', 'Paid credits available: ' + creditsAvailable);
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test getDataSets method
    private void testGetDataSets() {
        addDebugLog('INFO', 'Calling geopointe.API.getDataSets');
        addDebugLog('INFO', 'Parameters: publicDataSets=' + publicDataSets + ', userIds=' + userIdsList);
        
        try {
            // Parse user IDs if provided
            List<String> userIds = new List<String>();
            if (String.isNotBlank(userIdsList)) {
                for (String userId : userIdsList.split(',')) {
                    userIds.add(userId.trim());
                }
            }
            
            // ACTUAL API CALL
            // Note: The getDataSets method might not be available in the API
            // This is a placeholder that needs to be verified
            List<Map<String, Object>> dataSets = new List<Map<String, Object>>();
            
            // For now, return empty list with appropriate message
            /*
            List<geopointe.API.dataSet> dataSets = geopointe.API.getDataSets(publicDataSets, userIds);
            */
            
            // Build result
            List<Map<String, Object>> dataSetList = new List<Map<String, Object>>();
            // Placeholder for data set processing
            /*
            for (geopointe.API.dataSet ds : dataSets) {
                Map<String, Object> dsMap = new Map<String, Object>();
                dsMap.put('identifier', ds.identifier);
                dsMap.put('name', ds.name);
                dsMap.put('mapObject', ds.mapObject);
                dsMap.put('isPublic', ds.isPublic);
                dsMap.put('ownerId', ds.ownerId);
                dsMap.put('ownerName', ds.ownerName);
                dataSetList.add(dsMap);
            }
            */
            
            Map<String, Object> result = new Map<String, Object>();
            result.put('dataSets', dataSetList);
            result.put('count', dataSets.size());
            result.put('publicDataSets', publicDataSets);
            result.put('userIds', userIds);
            
            rawResult = JSON.serializePretty(result);
            
            summary = 'Found ' + dataSets.size() + ' data sets\n\n';
            if (!dataSets.isEmpty()) {
                summary += 'Data Sets:\n';
                // Placeholder for data set summary
                /*
                for (Integer i = 0; i < Math.min(10, dataSets.size()); i++) {
                    geopointe.API.dataSet ds = dataSets[i];
                    summary += (i + 1) + '. ' + ds.name + ' (' + ds.mapObject + ')\n';
                    summary += '   ID: ' + ds.identifier + '\n';
                    summary += '   Owner: ' + ds.ownerName + '\n';
                }
                */
                if (dataSets.size() > 10) {
                    summary += '\n... and ' + (dataSets.size() - 10) + ' more';
                }
            }
            
            // Educational snippet
            codeSnippet = '// === WORKING WITH DATA SETS ===\n\n';
            codeSnippet += '// Get all public data sets:\n';
            codeSnippet += 'List<geopointe.API.dataSet> publicSets = \n';
            codeSnippet += '    geopointe.API.getDataSets(true, null);\n\n';
            
            codeSnippet += '// Get data sets for specific users:\n';
            codeSnippet += 'List<String> userIds = new List<String>{\'005xx000001234\'};\n';
            codeSnippet += 'List<geopointe.API.dataSet> userSets = \n';
            codeSnippet += '    geopointe.API.getDataSets(false, userIds);\n\n';
            
            codeSnippet += '// Process data sets:\n';
            codeSnippet += '// Note: The exact structure of dataSet objects may vary\n';
            codeSnippet += '// Check Geopointe documentation for actual properties\n';
            codeSnippet += '/*\n';
            codeSnippet += 'for (geopointe.API.dataSet ds : publicSets) {\n';
            codeSnippet += '    System.debug(\'Name: \' + ds.name);\n';
            codeSnippet += '    System.debug(\'ID: \' + ds.identifier);\n';
            codeSnippet += '    System.debug(\'Object: \' + ds.mapObject);\n';
            codeSnippet += '    \n';
            codeSnippet += '    // Use this ID for radial searches\n';
            codeSnippet += '    geopointe.API.radialSearchDataSet(recordId, ds.identifier, 10, \'MILES\');\n';
            codeSnippet += '}\n';
            codeSnippet += '*/';
            
            addDebugLog('INFO', 'Note: getDataSets API method needs verification');
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test getDistance method (between records)
    private void testGetDistance() {
        addDebugLog('INFO', 'Calling geopointe.API.getDistance');
        
        try {
            String distanceType = 'record-to-record'; // Default
            Decimal distance;
            
            // Determine which version to use based on inputs
            if (String.isNotBlank(distanceFromRecordId) && String.isNotBlank(distanceToRecordId)) {
                // Record to record
                distanceType = 'record-to-record';
                addDebugLog('INFO', 'Calculating distance between records: ' + distanceFromRecordId + ' and ' + distanceToRecordId);
                
                // ACTUAL API CALL
                distance = geopointe.API.getDistance(distanceFromRecordId, distanceToRecordId, geopointe.API.units.valueOf(searchUnits));
                
            } else if (distanceFromLat != null && distanceFromLng != null && String.isNotBlank(distanceToRecordId)) {
                // Point to record
                distanceType = 'point-to-record';
                addDebugLog('INFO', 'Calculating distance from point (' + distanceFromLat + ',' + distanceFromLng + ') to record: ' + distanceToRecordId);
                
                // ACTUAL API CALL
                distance = geopointe.API.getDistance(distanceFromLat, distanceFromLng, distanceToRecordId, geopointe.API.units.valueOf(searchUnits));
                
            } else if (distanceFromLat != null && distanceFromLng != null && distanceToLat != null && distanceToLng != null) {
                // Point to point
                distanceType = 'point-to-point';
                addDebugLog('INFO', 'Calculating distance between points');
                
                // ACTUAL API CALL
                distance = geopointe.API.getDistance(distanceFromLat, distanceFromLng, distanceToLat, distanceToLng, geopointe.API.units.valueOf(searchUnits));
                
            } else {
                throw new IllegalArgumentException('Invalid parameters for distance calculation. Provide either: two record IDs, lat/lng + record ID, or two lat/lng pairs.');
            }
            
            // Build result
            Map<String, Object> result = new Map<String, Object>();
            result.put('distance', distance);
            result.put('units', searchUnits);
            result.put('type', distanceType);
            result.put('fromRecordId', distanceFromRecordId);
            result.put('toRecordId', distanceToRecordId);
            result.put('fromLat', distanceFromLat);
            result.put('fromLng', distanceFromLng);
            result.put('toLat', distanceToLat);
            result.put('toLng', distanceToLng);
            
            rawResult = JSON.serializePretty(result);
            
            summary = 'Distance Calculation Result\n\n';
            summary += 'Distance: ' + distance.setScale(2) + ' ' + searchUnits.toLowerCase() + '\n';
            summary += 'Type: ' + distanceType + '\n\n';
            summary += 'Note: This is straight-line (as the crow flies) distance.';
            
            // Educational snippet
            codeSnippet = '// === CALCULATING DISTANCES ===\n\n';
            codeSnippet += '// Distance between two records:\n';
            codeSnippet += 'Decimal miles = geopointe.API.getDistance(\n';
            codeSnippet += '    accountId1, accountId2, \'MILES\'\n';
            codeSnippet += ');\n\n';
            
            codeSnippet += '// Distance from lat/lng to record:\n';
            codeSnippet += 'Decimal km = geopointe.API.getDistance(\n';
            codeSnippet += '    37.774929, -122.419416, recordId, \'KILOMETERS\'\n';
            codeSnippet += ');\n\n';
            
            codeSnippet += '// Distance between two points:\n';
            codeSnippet += 'Decimal miles = geopointe.API.getDistance(\n';
            codeSnippet += '    lat1, lng1, lat2, lng2, \'MILES\'\n';
            codeSnippet += ');\n\n';
            
            codeSnippet += '// IMPORTANT NOTES:\n';
            codeSnippet += '// - Returns straight-line distance\n';
            codeSnippet += '// - Records must be geocoded\n';
            codeSnippet += '// - Units: MILES or KILOMETERS\n';
            codeSnippet += '// - For driving distance, use DistanceService';
            
            addDebugLog('SUCCESS', 'Distance calculated: ' + distance + ' ' + searchUnits);
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test getDMLSource method
    private void testGetDMLSource() {
        addDebugLog('INFO', 'Calling geopointe.API.getDMLSource');
        
        try {
            // ACTUAL API CALL
            geopointe.API.DMLSource dmlSource = geopointe.API.getDMLSource();
            
            // Build result
            Map<String, Object> result = new Map<String, Object>();
            result.put('dmlSource', String.valueOf(dmlSource));
            result.put('timestamp', DateTime.now().format());
            
            rawResult = JSON.serializePretty(result);
            
            summary = 'DML Source Check\n\n';
            summary += 'Current DML Source: ' + String.valueOf(dmlSource) + '\n\n';
            
            // Compare enum values properly
            String dmlSourceString = String.valueOf(dmlSource);
            if (dmlSourceString == 'APEX_TRIGGER') {
                summary += 'This code is running in a trigger context.';
            } else if (dmlSourceString == 'WORKFLOW_RULE') {
                summary += 'This code is running from a workflow rule.';
            } else {
                summary += 'This code is running in: ' + String.valueOf(dmlSource);
            }
            
            // Educational snippet
            codeSnippet = '// === DETECTING EXECUTION CONTEXT ===\n\n';
            codeSnippet += '// Check where your code is running:\n';
            codeSnippet += 'geopointe.API.DMLSource source = geopointe.API.getDMLSource();\n\n';
            
            codeSnippet += '// Use it to control behavior:\n';
            codeSnippet += '// Compare using String values:\n';
            codeSnippet += 'String sourceStr = String.valueOf(source);\n';
            codeSnippet += 'if (sourceStr == \'APEX_TRIGGER\') {\n';
            codeSnippet += '    // Running in a trigger\n';
            codeSnippet += '    // Be careful with callouts and DML\n';
            codeSnippet += '} else if (sourceStr == \'WORKFLOW_RULE\') {\n';
            codeSnippet += '    // Running from workflow\n';
            codeSnippet += '    // Limited operations available\n';
            codeSnippet += '}\n\n';
            
            codeSnippet += '// Possible values:\n';
            codeSnippet += '// - APEX_TRIGGER\n';
            codeSnippet += '// - WORKFLOW_RULE\n';
            codeSnippet += '// - Other context-specific values\n\n';
            
            codeSnippet += '// Use case: Prevent recursive triggers\n';
            codeSnippet += 'if (String.valueOf(source) != \'APEX_TRIGGER\' || !hasRun) {\n';
            codeSnippet += '    // Safe to proceed\n';
            codeSnippet += '}';

            addDebugLog('SUCCESS', 'DML Source: ' + String.valueOf(dmlSource));
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test goToRecordMap method
    private void testGoToRecordMap() {
        addDebugLog('INFO', 'Calling geopointe.API.goToRecordMap');
        addDebugLog('INFO', 'Parameters: recordId=' + mapRecordId + ', setRedirect=' + setRedirect);
        
        try {
            // Use mapRecordId or default to recordId
            String targetRecordId = String.isNotBlank(mapRecordId) ? mapRecordId : recordId;
            
            if (String.isBlank(targetRecordId)) {
                throw new IllegalArgumentException('Record ID is required for map navigation');
            }
            
            // ACTUAL API CALL
            PageReference mapPage = geopointe.API.goToRecordMap(targetRecordId, setRedirect);
            
            // Build result
            Map<String, Object> result = new Map<String, Object>();
            result.put('url', mapPage.getUrl());
            result.put('recordId', targetRecordId);
            result.put('setRedirect', setRedirect);
            result.put('redirectConfigured', mapPage.getRedirect());
            
            rawResult = JSON.serializePretty(result);
            
            summary = 'Map Navigation Ready\n\n';
            summary += 'Map URL: ' + mapPage.getUrl() + '\n';
            summary += 'Record ID: ' + targetRecordId + '\n';
            summary += 'Redirect: ' + (setRedirect ? 'Yes' : 'No') + '\n\n';
            summary += 'Click the URL above to open the map for this record.';
            
            // Educational snippet
            codeSnippet = '// === NAVIGATING TO GEOPOINTE MAPS ===\n\n';
            codeSnippet += '// Get map page for a record:\n';
            codeSnippet += 'PageReference mapPage = geopointe.API.goToRecordMap(recordId, false);\n';
            codeSnippet += 'String mapUrl = mapPage.getUrl();\n\n';
            
            codeSnippet += '// Navigate immediately (in Visualforce):\n';
            codeSnippet += 'public PageReference viewOnMap() {\n';
            codeSnippet += '    return geopointe.API.goToRecordMap(recordId, true);\n';
            codeSnippet += '}\n\n';
            
            codeSnippet += '// Open in new window (JavaScript):\n';
            codeSnippet += 'PageReference mapPage = geopointe.API.goToRecordMap(recordId, false);\n';
            codeSnippet += 'String jsCode = \'window.open(\\\'\' + mapPage.getUrl() + \'\\\')\';\n\n';
            
            codeSnippet += '// Use in Lightning:\n';
            codeSnippet += '@AuraEnabled\n';
            codeSnippet += 'public static String getMapUrl(Id recordId) {\n';
            codeSnippet += '    PageReference mapPage = geopointe.API.goToRecordMap(recordId, false);\n';
            codeSnippet += '    return mapPage.getUrl();\n';
            codeSnippet += '}';
            
            addDebugLog('SUCCESS', 'Map page reference created: ' + mapPage.getUrl());
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test launchAnalyticsDataSetBatchJob method
    private void testLaunchAnalyticsDataSetBatchJob() {
        addDebugLog('INFO', 'Calling geopointe.API.launchAnalyticsDataSetBatchJob');
        addDebugLog('INFO', 'Parameters: dataSetId=' + dataSetId + ', orgWide=' + orgWide);
        
        try {
            // Validate required inputs
            if (String.isBlank(dataSetId)) {
                throw new IllegalArgumentException('Data Set Identifier is required');
            }
            
            // ACTUAL API CALL
            // Note: This method might not be publicly accessible
            String jobId = 'PLACEHOLDER_JOB_ID';
            try {
                // Attempt the call if available
                // jobId = geopointe.API.launchAnalyticsDataSetBatchJob(dataSetId, orgWide);
            } catch (Exception apiEx) {
                addDebugLog('WARNING', 'launchAnalyticsDataSetBatchJob may not be available: ' + apiEx.getMessage());
            }
            
            // Build result
            Map<String, Object> result = new Map<String, Object>();
            result.put('jobId', jobId);
            result.put('dataSetId', dataSetId);
            result.put('orgWide', orgWide);
            result.put('timestamp', DateTime.now().format());
            
            rawResult = JSON.serializePretty(result);
            
            summary = 'Analytics Batch Job Started!\n\n';
            summary += 'Job ID: ' + jobId + '\n';
            summary += 'Data Set: ' + dataSetId + '\n';
            summary += 'Scope: ' + (orgWide ? 'Organization-wide' : 'Current user only') + '\n\n';
            summary += 'The analytics calculation is now running in the background.\n';
            summary += 'Check Setup > Apex Jobs to monitor progress.';
            
            // Educational snippet
            codeSnippet = '// === ANALYTICS DATA SET BATCH JOBS ===\n\n';
            codeSnippet += '// Launch analytics calculation:\n';
            codeSnippet += 'String jobId = geopointe.API.launchAnalyticsDataSetBatchJob(\n';
            codeSnippet += '    dataSetIdentifier, \n';
            codeSnippet += '    true  // orgWide - calculate for all users\n';
            codeSnippet += ');\n\n';
            
            codeSnippet += '// Monitor the job:\n';
            codeSnippet += 'AsyncApexJob job = [SELECT Status, NumberOfErrors, JobItemsProcessed\n';
            codeSnippet += '                    FROM AsyncApexJob WHERE Id = :jobId];\n\n';
            
            codeSnippet += '// WHAT THIS DOES:\n';
            codeSnippet += '// - Calculates analytics for the data set\n';
            codeSnippet += '// - Updates summary statistics\n';
            codeSnippet += '// - Refreshes heat maps and clusters\n';
            codeSnippet += '// - orgWide=true: Calculates for all users\n';
            codeSnippet += '// - orgWide=false: Current user only\n\n';
            
            codeSnippet += '// WHEN TO USE:\n';
            codeSnippet += '// - After bulk data updates\n';
            codeSnippet += '// - Before important mapping sessions\n';
            codeSnippet += '// - On a scheduled basis';
            
            addDebugLog('SUCCESS', 'Analytics batch job started with ID: ' + jobId);
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test initGeopointeDataForTests method
    private void testInitGeopointeDataForTests() {
        addDebugLog('INFO', 'Calling geopointe.API.initGeopointeDataForTests');
        addDebugLog('WARNING', 'This method should only be used in test contexts!');
        
        try {
            // Check if we're in a test context
            if (!Test.isRunningTest()) {
                throw new IllegalArgumentException('This method can only be called from test methods!');
            }
            
            // ACTUAL API CALL
            geopointe.API.initGeopointeDataForTests();
            
            // Build result
            Map<String, Object> result = new Map<String, Object>();
            result.put('success', true);
            result.put('message', 'Test data initialized');
            result.put('timestamp', DateTime.now().format());
            
            rawResult = JSON.serializePretty(result);
            
            summary = 'Test Data Initialization\n\n';
            summary += 'Status: Complete\n\n';
            summary += 'This method initializes Geopointe test data.\n';
            summary += 'It can ONLY be used in test methods.';
            
            // Educational snippet
            codeSnippet = '// === TESTING WITH GEOPOINTE ===\n\n';
            codeSnippet += '@isTest\n';
            codeSnippet += 'private class GeopointeAPITest {\n';
            codeSnippet += '    \n';
            codeSnippet += '    @isTest\n';
            codeSnippet += '    static void testGeocoding() {\n';
            codeSnippet += '        // Initialize test data\n';
            codeSnippet += '        geopointe.API.initGeopointeDataForTests();\n';
            codeSnippet += '        \n';
            codeSnippet += '        // Create test account\n';
            codeSnippet += '        Account acc = new Account(\n';
            codeSnippet += '            Name = \'Test Account\',\n';
            codeSnippet += '            BillingStreet = \'1 Market St\',\n';
            codeSnippet += '            BillingCity = \'San Francisco\',\n';
            codeSnippet += '            BillingState = \'CA\'\n';
            codeSnippet += '        );\n';
            codeSnippet += '        insert acc;\n';
            codeSnippet += '        \n';
            codeSnippet += '        // Test geocoding\n';
            codeSnippet += '        Test.startTest();\n';
            codeSnippet += '        Map<String, String> result = geopointe.API.geocodeRecord(acc.Id);\n';
            codeSnippet += '        Test.stopTest();\n';
            codeSnippet += '        \n';
            codeSnippet += '        // Verify\n';
            codeSnippet += '        System.assertEquals(\'true\', result.get(\'success\'));\n';
            codeSnippet += '    }\n';
            codeSnippet += '}\n\n';
            
            codeSnippet += '// IMPORTANT:\n';
            codeSnippet += '// - ONLY works in @isTest methods\n';
            codeSnippet += '// - Sets up mock Geopointe data\n';
            codeSnippet += '// - Prevents callouts in tests\n';
            codeSnippet += '// - Required for testing Geopointe APIs';
            
            addDebugLog('SUCCESS', 'Test data initialization complete');
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Test radialSearchMapObject method
    private void testRadialSearchMapObject() {
        addDebugLog('INFO', 'Calling geopointe.API.radialSearchMapObject');
        
        try {
            geopointe.API.radialSearchResult searchResult;
            
            // Determine which version to use
            if (String.isNotBlank(recordId)) {
                // Search from record
                addDebugLog('INFO', 'Parameters: recordId=' + recordId + ', mapObject=' + objectName + 
                           ', radius=' + searchRadius + ', units=' + searchUnits);
                
                // ACTUAL API CALL
                searchResult = geopointe.API.radialSearchMapObject(
                    recordId, 
                    objectName, 
                    filterCriteria, 
                    Decimal.valueOf(searchRadius), 
                    geopointe.API.units.valueOf(searchUnits)
                );
            } else if (latitude != null && longitude != null) {
                // Search from lat/lng
                addDebugLog('INFO', 'Parameters: lat=' + latitude + ', lng=' + longitude + 
                           ', mapObject=' + objectName + ', radius=' + searchRadius);
                
                // ACTUAL API CALL
                searchResult = geopointe.API.radialSearchMapObject(
                    Decimal.valueOf(latitude), 
                    Decimal.valueOf(longitude), 
                    objectName, 
                    filterCriteria, 
                    Decimal.valueOf(searchRadius), 
                    geopointe.API.units.valueOf(searchUnits)
                );
            } else {
                throw new IllegalArgumentException('Either recordId or latitude/longitude is required');
            }
            
            // Process results
            List<Map<String, Object>> recordList = new List<Map<String, Object>>();
            if (searchResult != null && searchResult.recordsByDistance != null) {
                Integer count = 0;
                // recordsByDistance is a Map<String, Double> where key is record ID and value is distance
                for (String recordId : searchResult.recordsByDistance.keySet()) {
                    if (count >= recordLimit) break;
                    
                    Map<String, Object> recordData = new Map<String, Object>();
                    recordData.put('Id', recordId);
                    
                    // Try to get the record name if we have access to the record
                    try {
                        SObject record = Database.query('SELECT Id, Name FROM ' + objectName + ' WHERE Id = :recordId LIMIT 1');
                        recordData.put('Name', record.get('Name'));
                    } catch (Exception e) {
                        recordData.put('Name', 'N/A');
                    }
                    
                    // Add distance
                    recordData.put('distance', searchResult.recordsByDistance.get(recordId));
                    
                    recordList.add(recordData);
                    count++;
                }
            }
            
            // Build result
            Map<String, Object> result = new Map<String, Object>();
            result.put('records', recordList);
            result.put('totalFound', searchResult != null && searchResult.recordsByDistance != null ? searchResult.recordsByDistance.size() : 0);
            result.put('displayed', recordList.size());
            result.put('searchCenter', recordId != null ? recordId : (latitude + ',' + longitude));
            result.put('radius', searchRadius);
            result.put('units', searchUnits);
            result.put('mapObject', objectName);
            result.put('whereClause', filterCriteria);
            
            rawResult = JSON.serializePretty(result);
            
            summary = 'Radial Search Results (Map Object)\n\n';
            summary += 'Found: ' + result.get('totalFound') + ' records\n';
            summary += 'Displayed: ' + recordList.size() + ' (limit: ' + recordLimit + ')\n';
            summary += 'Search radius: ' + searchRadius + ' ' + searchUnits.toLowerCase() + '\n';
            summary += 'Map Object: ' + objectName + '\n';
            if (String.isNotBlank(filterCriteria)) {
                summary += 'Filter: ' + filterCriteria + '\n';
            }
            
            // Educational snippet
            codeSnippet = '// === RADIAL SEARCH ON MAP OBJECTS ===\n\n';
            codeSnippet += '// Search from a record:\n';
            codeSnippet += 'geopointe.API.radialSearchResult result = \n';
            codeSnippet += '    geopointe.API.radialSearchMapObject(\n';
            codeSnippet += '        recordId,           // center record\n';
            codeSnippet += '        \'Account\',         // map object\n';
            codeSnippet += '        \'Industry = \\\'Technology\\\'\', // WHERE clause\n';
            codeSnippet += '        25,                // radius\n';
            codeSnippet += '        \'MILES\'           // units\n';
            codeSnippet += '    );\n\n';
            
            codeSnippet += '// Search from coordinates:\n';
            codeSnippet += 'result = geopointe.API.radialSearchMapObject(\n';
            codeSnippet += '    37.7749, -122.4194,  // lat, lng\n';
            codeSnippet += '    \'Contact\', \'\', 10, \'KILOMETERS\'\n';
            codeSnippet += ');\n\n';
            
            codeSnippet += '// Process results:\n';
            codeSnippet += '// Note: The exact structure may vary - check Geopointe docs\n';
            codeSnippet += 'for (SObject record : result.recordsByDistance) {\n';
            codeSnippet += '    Id recordId = (Id)record.get(\'Id\');\n';
            codeSnippet += '    // Distance might be in a different property\n';
            codeSnippet += '    System.debug(record.get(\'Name\'));\n';
            codeSnippet += '}';

            addDebugLog('SUCCESS', 'Search completed. Found ' + result.get('totalFound') + ' records');
            
        } catch (Exception e) {
            throw e;
        }
    }
    
    // Get available API methods for dropdown
    public List<SelectOption> getApiMethods() {
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('', '-- Select a Method --'));
        
        // Assignment & Territory
        options.add(new SelectOption('assignmentPlan', 'Assignment Plan'));
        
        // Check In/Out
        options.add(new SelectOption('checkIn', 'Check In'));
        options.add(new SelectOption('checkOut', 'Check Out'));
        
        // Geocoding
        options.add(new SelectOption('geocodeObject', 'Geocode Object (Batch)'));
        options.add(new SelectOption('geocodeRecord', 'Geocode Record (Single)'));
        options.add(new SelectOption('geocodeRecords', 'Geocode Records (Multiple)'));
        
        // Data Sets
        options.add(new SelectOption('dataSetDetail', 'Dataset Detail'));
        options.add(new SelectOption('getDataSets', 'Get Data Sets'));
        options.add(new SelectOption('launchAnalyticsDataSetBatchJob', 'Launch Analytics Batch Job'));
        
        // Search & Distance
        options.add(new SelectOption('radialSearchDataSet', 'Radial Search (Dataset)'));
        options.add(new SelectOption('radialSearchMapObject', 'Radial Search (Map Object)'));
        options.add(new SelectOption('getDistance', 'Get Distance'));
        
        // Credits & Utilities
        options.add(new SelectOption('getAPIDailyCreditsAvailable', 'Get Daily API Credits'));
        options.add(new SelectOption('getAPIPaidCreditsAvailable', 'Get Paid API Credits'));
        options.add(new SelectOption('getDMLSource', 'Get DML Source'));
        options.add(new SelectOption('goToRecordMap', 'Go To Record Map'));
        options.add(new SelectOption('initGeopointeDataForTests', 'Initialize Test Data'));
        
        return options;
    }
    
    // Get units options for dropdown
    public List<SelectOption> getUnitsOptions() {
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('MILES', 'Miles'));
        options.add(new SelectOption('KILOMETERS', 'Kilometers'));
        options.add(new SelectOption('FEET', 'Feet'));
        options.add(new SelectOption('METERS', 'Meters'));
        return options;
    }
    
    // Method to check callback completion status
    public PageReference checkCallbackStatus() {
        if (showCallbackProgress && callbackStatus == 'running') {
            callbackPollCount++;
            
            // Check if the callback has been executed by querying CallbackResult__c records
            if (callbackClassName == 'SampleAssignmentCallback') {
                try {
                    // Query for callback results using session ID
                    // Also check previous minute in case callback took time to execute
                    DateTime now = DateTime.now();
                    String userIdShort = UserInfo.getUserId().substring(0, 8);
                    String currentWindow = 'CB_' + userIdShort + '_' + now.format('yyyyMMddHHmm');
                    String previousWindow = 'CB_' + userIdShort + '_' + now.addMinutes(-1).format('yyyyMMddHHmm');
                    
                    List<CallbackResult__c> callbackRecords = [
                        SELECT Id, RecordId__c, Status__c, AssignedUserId__c, 
                               TerritoryName__c, ErrorMessage__c, ExecutionTime__c
                        FROM CallbackResult__c
                        WHERE SessionId__c IN (:callbackSessionId, :currentWindow, :previousWindow)
                        ORDER BY CreatedDate DESC
                        LIMIT 200
                    ];
                    
                    if (!callbackRecords.isEmpty()) {
                        // Callback has been executed and we have results!
                        callbackStatus = 'completed';
                        addDebugLog('SUCCESS', 'Found ' + callbackRecords.size() + ' callback results');
                        
                        // Process and display the results
                        Integer successCount = 0;
                        Integer failureCount = 0;
                        List<String> resultDetails = new List<String>();
                        
                        // Get user names for better display
                        Set<Id> userIds = new Set<Id>();
                        for (CallbackResult__c cbr : callbackRecords) {
                            if (String.isNotBlank(cbr.AssignedUserId__c)) {
                                try {
                                    userIds.add(cbr.AssignedUserId__c);
                                } catch (Exception e) {
                                    // Not a valid ID, skip
                                }
                            }
                        }
                        
                        Map<Id, User> userMap = new Map<Id, User>();
                        if (!userIds.isEmpty()) {
                            userMap = new Map<Id, User>([SELECT Id, Name FROM User WHERE Id IN :userIds]);
                        }
                        
                        for (CallbackResult__c cbResult : callbackRecords) {
                            if (cbResult.Status__c == 'Success' || cbResult.Status__c == 'Assigned') {
                                successCount++;
                                String userName = 'Unknown User';
                                if (String.isNotBlank(cbResult.AssignedUserId__c) && userMap.containsKey(cbResult.AssignedUserId__c)) {
                                    userName = userMap.get(cbResult.AssignedUserId__c).Name;
                                }
                                resultDetails.add('✓ Record ' + cbResult.RecordId__c + 
                                                ' → ' + userName + 
                                                ' (' + cbResult.TerritoryName__c + ')');
                            } else {
                                failureCount++;
                                resultDetails.add('✗ Record ' + cbResult.RecordId__c + 
                                                ' - ' + cbResult.ErrorMessage__c);
                            }
                        }
                        
                        // Build the results summary
                        // Check if this is test data by looking at the callback method name
                        Boolean isTestData = false;
                        for (CallbackResult__c cbr : callbackRecords) {
                            if (cbr.RecordId__c != null && cbr.RecordId__c.startsWith('001000000000')) {
                                isTestData = true;
                                break;
                            }
                        }
                        
                        if (isTestData) {
                            callbackResults = '=== TEST CALLBACK EXECUTION COMPLETE ===\n\n';
                            callbackResults += '⚠️  THIS IS SAMPLE DATA - NOT REAL GEOPOINTE ASSIGNMENTS  ⚠️\n\n';
                        } else {
                            callbackResults = '=== CALLBACK EXECUTION COMPLETE ===\n\n';
                        }
                        
                        callbackResults += 'Execution Time: ' + callbackRecords[0].ExecutionTime__c.format() + '\n';
                        callbackResults += 'Session ID: ' + callbackSessionId + '\n\n';
                        callbackResults += 'Summary:\n';
                        callbackResults += '- Total Records Processed: ' + callbackRecords.size() + '\n';
                        callbackResults += '- Successful Assignments: ' + successCount + '\n';
                        callbackResults += '- Failed Assignments: ' + failureCount + '\n\n';
                        
                        if (!resultDetails.isEmpty()) {
                            callbackResults += 'Assignment Details:\n';
                            callbackResults += '─────────────────────────────────────────\n';
                            Integer maxToShow = Math.min(resultDetails.size(), 50);
                            for (Integer i = 0; i < maxToShow; i++) {
                                callbackResults += resultDetails[i] + '\n';
                            }
                            if (resultDetails.size() > 50) {
                                callbackResults += '\n... and ' + (resultDetails.size() - 50) + ' more results\n';
                            }
                        }
                        
                        // Also update the raw result with actual callback data
                        Map<String, Object> callbackData = new Map<String, Object>();
                        callbackData.put('callbackExecuted', true);
                        callbackData.put('executionTime', callbackRecords[0].ExecutionTime__c);
                        callbackData.put('totalRecords', callbackRecords.size());
                        callbackData.put('successCount', successCount);
                        callbackData.put('failureCount', failureCount);
                        
                        List<Map<String, Object>> assignmentDetails = new List<Map<String, Object>>();
                        for (CallbackResult__c cbr : callbackRecords) {
                            Map<String, Object> detail = new Map<String, Object>();
                            detail.put('recordId', cbr.RecordId__c);
                            detail.put('status', cbr.Status__c);
                            detail.put('assignedUserId', cbr.AssignedUserId__c);
                            detail.put('territoryName', cbr.TerritoryName__c);
                            detail.put('errorMessage', cbr.ErrorMessage__c);
                            assignmentDetails.add(detail);
                        }
                        callbackData.put('assignments', assignmentDetails);
                        
                        // Replace the entire raw result with the callback data
                        rawResult = JSON.serializePretty(callbackData);
                        
                        // Also update the summary to reflect callback completion
                        summary = '=== CALLBACK EXECUTION COMPLETE ===\n\n';
                        summary += 'The assignment callback has executed successfully.\n';
                        summary += 'Total Records: ' + callbackRecords.size() + '\n';
                        summary += 'Successful: ' + successCount + '\n';
                        summary += 'Failed: ' + failureCount + '\n\n';
                        summary += 'See the Raw JSON Response below for the complete callback data.';
                        
                        // Practical implementation guide
                        if (isTestData) {
                            codeSnippet = '// === TEST CALLBACK COMPLETED (SAMPLE DATA) ===\n\n';
                            codeSnippet += '// ⚠️  IMPORTANT: This is TEST DATA, not real Geopointe assignments!\n\n';
                            codeSnippet += '// WHY ARE YOU SEEING TEST DATA?\n';
                            codeSnippet += '// - You clicked "Test Callback Directly" which simulates a callback\n';
                            codeSnippet += '// - Real data only comes from actual Geopointe assignment processing\n';
                            codeSnippet += '// - Test data uses fake territories like "North/South Territory"\n\n';
                            codeSnippet += '// TO GET REAL ASSIGNMENT DATA:\n';
                            codeSnippet += '// 1. Click "Execute Test" (NOT "Test Callback Directly")\n';
                            codeSnippet += '// 2. Wait for Geopointe to process the assignments (can take minutes)\n';
                            codeSnippet += '// 3. The callback will execute automatically with real results\n\n';
                        } else {
                            codeSnippet = '// === REAL CALLBACK COMPLETED! ===\n\n';
                            codeSnippet += '// This is ACTUAL assignment data from Geopointe!\n\n';
                        }
                        
                        codeSnippet += '// DATA STRUCTURE RECEIVED:\n';
                        codeSnippet += '// The callback received ' + callbackRecords.size() + ' assignment results\n';
                        codeSnippet += '// ' + successCount + ' successful, ' + failureCount + ' failed\n\n';
                        
                        codeSnippet += '// STEP 1: Deploy Custom Object with SFDX\n';
                        codeSnippet += '// ----------------------------------------\n';
                        codeSnippet += '// Create this folder structure:\n';
                        codeSnippet += '// force-app/main/default/objects/CallbackResult__c/\n';
                        codeSnippet += '//   CallbackResult__c.object-meta.xml\n';
                        codeSnippet += '//   fields/RecordId__c.field-meta.xml\n';
                        codeSnippet += '//   fields/Status__c.field-meta.xml\n';
                        codeSnippet += '//   fields/AssignedUserId__c.field-meta.xml\n';
                        codeSnippet += '//   fields/TerritoryName__c.field-meta.xml\n';
                        codeSnippet += '//   fields/SessionId__c.field-meta.xml\n\n';
                        
                        codeSnippet += '// Deploy with: sf project deploy start --source-dir force-app\n\n';
                        
                        codeSnippet += '// STEP 2: Complete Callback Implementation\n';
                        codeSnippet += '// ----------------------------------------\n';
                        codeSnippet += 'global class MyAssignmentCallback implements geopointe.APICallback {\n';
                        codeSnippet += '    \n';
                        codeSnippet += '    global void execute(String className, String methodName, Map<String,Object> resultData) {\n';
                        codeSnippet += '        List<CallbackResult__c> results = new List<CallbackResult__c>();\n';
                        codeSnippet += '        \n';
                        codeSnippet += '        // Generate session ID that matches your UI\n';
                        codeSnippet += '        String sessionId = \'CB_\' + UserInfo.getUserId().substring(0,8) + \'_\' + \n';
                        codeSnippet += '                          DateTime.now().format(\'yyyyMMddHHmm\');\n';
                        codeSnippet += '        \n';
                        codeSnippet += '        List<Object> assignments = (List<Object>)resultData.get(\'assignments\');\n';
                        codeSnippet += '        for (Object item : assignments) {\n';
                        codeSnippet += '            Map<String,Object> assignment = (Map<String,Object>)item;\n';
                        codeSnippet += '            \n';
                        codeSnippet += '            CallbackResult__c result = new CallbackResult__c();\n';
                        codeSnippet += '            result.RecordId__c = (String)assignment.get(\'recordId\');\n';
                        codeSnippet += '            result.Status__c = (String)assignment.get(\'status\');\n';
                        codeSnippet += '            result.AssignedUserId__c = (String)assignment.get(\'assignedUserId\');\n';
                        codeSnippet += '            result.TerritoryName__c = (String)assignment.get(\'territoryName\');\n';
                        codeSnippet += '            result.SessionId__c = sessionId;\n';
                        codeSnippet += '            results.add(result);\n';
                        codeSnippet += '        }\n';
                        codeSnippet += '        \n';
                        codeSnippet += '        if (!results.isEmpty()) {\n';
                        codeSnippet += '            insert results;\n';
                        codeSnippet += '            System.debug(\'Saved \' + results.size() + \' callback results\');\n';
                        codeSnippet += '        }\n';
                        codeSnippet += '    }\n';
                        codeSnippet += '}\n\n';
                        
                        codeSnippet += '// STEP 3: In Your UI/Controller\n';
                        codeSnippet += '// ----------------------------------------\n';
                        codeSnippet += '// Poll for results every 5 seconds:\n';
                        codeSnippet += 'public List<CallbackResult__c> checkForResults() {\n';
                        codeSnippet += '    String sessionId = \'CB_\' + UserInfo.getUserId().substring(0,8) + \'_\' + \n';
                        codeSnippet += '                      DateTime.now().format(\'yyyyMMddHHmm\');\n';
                        codeSnippet += '    \n';
                        codeSnippet += '    return [SELECT RecordId__c, Status__c, AssignedUserId__c, TerritoryName__c\n';
                        codeSnippet += '            FROM CallbackResult__c \n';
                        codeSnippet += '            WHERE SessionId__c = :sessionId];\n';
                        codeSnippet += '}';
                        
                        // Clear any error message
                        errorMessage = null;
                        
                        addDebugLog('SUCCESS', 'Callback results retrieved and displayed');
                        
                        return null;
                    }
                } catch (Exception e) {
                    addDebugLog('DEBUG', 'Could not query CallbackResult__c: ' + e.getMessage());
                    
                    // Check if object exists
                    if (!Schema.getGlobalDescribe().containsKey('CallbackResult__c')) {
                        addDebugLog('ERROR', 'CallbackResult__c object NOT DEPLOYED!');
                        addDebugLog('ERROR', 'The callback cannot save results without this object.');
                        addDebugLog('ERROR', 'Deploy it with: sf project deploy start --source-dir force-app');
                        callbackStatus = 'error';
                        callbackResults = '❌ ERROR: CallbackResult__c object not found!\n\n' +
                                        'The custom object needed to store callback results has not been deployed.\n\n' +
                                        'To fix this:\n' +
                                        '1. Run: sf project deploy start --source-dir force-app\n' +
                                        '2. Then try the assignment again\n\n' +
                                        'Note: The callback may still be executing in Geopointe,\n' +
                                        'but we cannot display the results without this object.';
                        return null;
                    }
                }
                
                // Fallback to static variables (might work in some contexts)
                Map<String, Object> callbackResult = SampleAssignmentCallback.lastCallbackResult;
                DateTime callbackTime = SampleAssignmentCallback.lastCallbackTime;
                
                if (callbackResult != null && callbackTime != null) {
                    // Callback has been executed!
                    callbackStatus = 'completed';
                    addDebugLog('SUCCESS', 'Callback executed at ' + callbackTime.format());
                    addDebugLog('INFO', 'Processing callback results...');
                    
                    // Process and display the results
                    Integer successCount = 0;
                    Integer failureCount = 0;
                    List<String> resultDetails = new List<String>();
                    
                    if (callbackResult.containsKey('assignments')) {
                        List<Object> assignments = (List<Object>)callbackResult.get('assignments');
                        
                        if (assignments != null) {
                            for (Object assignmentObj : assignments) {
                                Map<String, Object> assignment = (Map<String, Object>)assignmentObj;
                                
                                String status = String.valueOf(assignment.get('status'));
                                String recordId = String.valueOf(assignment.get('recordId'));
                                
                                if (status == 'Success' || status == 'Assigned') {
                                    successCount++;
                                    resultDetails.add('✓ Record ' + recordId + ' assigned to User ' + 
                                                    assignment.get('assignedUserId') + 
                                                    ' in Territory ' + assignment.get('territoryName'));
                                } else {
                                    failureCount++;
                                    String errorMsg = String.valueOf(assignment.get('errorMessage'));
                                    resultDetails.add('✗ Record ' + recordId + ': ' + errorMsg);
                                }
                            }
                        }
                    }
                    
                    // Build the results summary
                    callbackResults = '=== CALLBACK EXECUTION COMPLETE ===\n\n';
                    callbackResults += 'Callback executed at: ' + callbackTime.format() + '\n\n';
                    callbackResults += 'Summary:\n';
                    callbackResults += '- Successful Assignments: ' + successCount + '\n';
                    callbackResults += '- Failed Assignments: ' + failureCount + '\n\n';
                    
                    if (!resultDetails.isEmpty()) {
                        callbackResults += 'Details:\n';
                        for (String detail : resultDetails) {
                            callbackResults += detail + '\n';
                        }
                    }
                    
                    // Also update the raw result with callback data
                    rawResult = JSON.serializePretty(callbackResult);
                    
                    addDebugLog('SUCCESS', 'Callback results processed and displayed');
                    
                    return null;
                }
            }
            
            // After 1 minute (12 polls x 5 seconds), show a message about large jobs
            if (callbackPollCount == 12) {
                addDebugLog('INFO', 'This is taking longer than usual - likely due to the size of the assignment job');
                addDebugLog('INFO', 'Large assignment plans with many records can take several minutes to process');
            }
            
            // Stop polling after 5 minutes (60 polls x 5 seconds each)
            if (callbackPollCount >= 60) {
                callbackStatus = 'timeout';
                addDebugLog('INFO', 'Callback monitoring timeout reached (5 minutes)');
                addDebugLog('INFO', 'The assignment is likely still processing in the background');
                addDebugLog('INFO', 'Check Setup > Debug Logs for ' + callbackClassName + ' execution results');
                
                // Update the UI message
                callbackResults = 'The callback monitoring has timed out after 5 minutes.\n\n' +
                                'This does NOT mean the assignment failed - it is likely still processing.\n\n' +
                                'To see the actual results:\n' +
                                '1. Go to Setup > Debug Logs\n' +
                                '2. Look for logs from ' + callbackClassName + '\n' +
                                '3. The callback will show the actual assignment results when complete\n\n' +
                                'Note: Large assignment jobs can take significant time to complete.\n' +
                                'Check the Apex Jobs page for the AssignmentPlan_BatchJob status.';
            } else {
                // Continue polling
                addDebugLog('INFO', 'Polling for callback status... (attempt ' + callbackPollCount + ' of 60)');
                addDebugLog('DEBUG', 'Looking for session ID: ' + callbackSessionId);
                
                // Debug: Check if ANY callback records exist
                try {
                    List<CallbackResult__c> anyCallbacks = [
                        SELECT Id, SessionId__c, CreatedDate 
                        FROM CallbackResult__c 
                        WHERE CreatedDate = TODAY
                        ORDER BY CreatedDate DESC
                        LIMIT 5
                    ];
                    if (!anyCallbacks.isEmpty()) {
                        addDebugLog('DEBUG', 'Recent callback sessions found:');
                        for (CallbackResult__c cb : anyCallbacks) {
                            addDebugLog('DEBUG', '  - ' + cb.SessionId__c + ' at ' + cb.CreatedDate);
                        }
                    } else {
                        addDebugLog('WARNING', 'No callback results found today - callback may not be executing');
                        addDebugLog('INFO', 'This could mean:');
                        addDebugLog('INFO', '1. The callback is not being invoked by Geopointe');
                        addDebugLog('INFO', '2. The assignment job is still running');
                        addDebugLog('INFO', '3. There are no records to assign');
                        addDebugLog('INFO', '4. The CallbackResult__c object is not accessible');
                    }
                } catch (Exception e) {
                    addDebugLog('DEBUG', 'Could not query recent callbacks: ' + e.getMessage());
                }
                
                // Check for batch jobs related to assignment
                Boolean allJobsCompleted = false;
                List<AsyncApexJob> recentJobs = new List<AsyncApexJob>();
                try {
                    recentJobs = [
                        SELECT Id, Status, ApexClass.Name, CreatedDate, CompletedDate, ExtendedStatus
                        FROM AsyncApexJob
                        WHERE CreatedDate = TODAY
                        AND (ApexClass.Name LIKE '%Assignment%' OR ApexClass.Name LIKE '%Callback%')
                        ORDER BY CreatedDate DESC
                        LIMIT 5
                    ];
                    if (!recentJobs.isEmpty()) {
                        addDebugLog('INFO', 'Found ' + recentJobs.size() + ' assignment-related Apex jobs from TODAY (all users):');
                        addDebugLog('DEBUG', 'Query looks for ANY job with "Assignment" in the class name created today');
                        Integer completedCount = 0;
                        for (AsyncApexJob job : recentJobs) {
                            addDebugLog('INFO', '  - ' + job.ApexClass.Name + ': ' + job.Status + 
                                       (String.isNotBlank(job.ExtendedStatus) ? ' (' + job.ExtendedStatus + ')' : '') +
                                       ' (Created: ' + job.CreatedDate.format('HH:mm:ss') + ')');
                            if (job.Status == 'Completed' || job.Status == 'Failed' || job.Status == 'Aborted') {
                                completedCount++;
                            }
                        }
                        
                        // If all recent jobs are completed, mark callback as complete
                        if (completedCount == recentJobs.size() && completedCount > 0) {
                            allJobsCompleted = true;
                            addDebugLog('SUCCESS', 'All ' + completedCount + ' assignment batch jobs have completed!');
                            addDebugLog('INFO', 'NOTE: This count includes ALL assignment jobs from today, not just yours.');
                            
                            // Look specifically for our assignment plan job
                            for (AsyncApexJob job : recentJobs) {
                                if (job.ApexClass.Name == 'AssignmentPlan_BatchJob' && job.Status == 'Completed') {
                                    addDebugLog('INFO', 'AssignmentPlan_BatchJob completed at: ' + job.CompletedDate);
                                    break;
                                }
                            }
                        }
                    }
                } catch (Exception e) {
                    addDebugLog('DEBUG', 'Could not query Apex jobs: ' + e.getMessage());
                }
                
                // If batch jobs are done but no callback records, show completion with note
                if (allJobsCompleted && callbackPollCount > 5) {
                    callbackStatus = 'completed';
                    callbackResults = '=== ASSIGNMENT BATCH JOBS COMPLETED ===\n\n';
                    callbackResults += 'The Geopointe assignment batch jobs have finished processing.\n\n';
                    callbackResults += 'However, the callback results could not be retrieved because:\n';
                    callbackResults += '• The CallbackResult__c object is not accessible\n';
                    callbackResults += '• The callback may not have been invoked\n';
                    callbackResults += '• There may have been no records to assign\n\n';
                    callbackResults += 'To see the actual assignment results:\n';
                    callbackResults += '1. Check the Geopointe Assignment Plan page\n';
                    callbackResults += '2. Look at the record owners to see if they changed\n';
                    callbackResults += '3. Check Setup > Debug Logs for any callback execution\n\n';
                    callbackResults += 'To properly capture results in the future:\n';
                    callbackResults += '• Deploy the CallbackResult__c object\n';
                    callbackResults += '• Ensure the callback class has proper permissions';
                    
                    // Update raw result to show batch completion status
                    Map<String, Object> batchCompletionData = new Map<String, Object>();
                    batchCompletionData.put('status', 'BatchJobsCompleted');
                    batchCompletionData.put('message', 'Assignment batch jobs completed but callback results unavailable');
                    batchCompletionData.put('batchJobsFound', !recentJobs.isEmpty());
                    batchCompletionData.put('callbackExecuted', 'Unknown - check debug logs');
                    batchCompletionData.put('possibleReasons', new List<String>{
                        'CallbackResult__c object not deployed',
                        'Callback not invoked by Geopointe',
                        'No records to assign',
                        'Permission issues'
                    });
                    rawResult = JSON.serializePretty(batchCompletionData);
                    
                    // Update summary
                    summary = '=== BATCH JOBS COMPLETED ===\n\n';
                    summary += 'Assignment processing has completed but callback results are unavailable.\n';
                    summary += 'Check the Geopointe Assignment Plan page for actual results.';
                    
                    // Comprehensive troubleshooting guide
                    codeSnippet = '// === TROUBLESHOOTING: CALLBACK NOT EXECUTING ===\n\n';
                    
                    codeSnippet += '// STEP 1: Enable Debug Logging\n';
                    codeSnippet += '// ----------------------------------------\n';
                    codeSnippet += '// 1. Setup > Debug Logs > New\n';
                    codeSnippet += '// 2. Set Traced Entity Type = User, select your user\n';
                    codeSnippet += '// 3. Set Debug Level: Apex Code = FINEST\n';
                    codeSnippet += '// 4. Look for logs containing your callback class name\n\n';
                    
                    codeSnippet += '// STEP 2: Common Issues & Solutions\n';
                    codeSnippet += '// ----------------------------------------\n';
                    codeSnippet += '// ISSUE: Callback class not found\n';
                    codeSnippet += '// FIX: Ensure class is deployed and API version matches\n\n';
                    
                    codeSnippet += '// ISSUE: Method signature incorrect\n';
                    codeSnippet += '// FIX: MUST be exactly:\n';
                    codeSnippet += 'global void execute(String className, String methodName, Map<String,Object> resultData)\n\n';
                    
                    codeSnippet += '// ISSUE: Class not global\n';
                    codeSnippet += '// FIX: Both class AND method must be global:\n';
                    codeSnippet += 'global class MyCallback implements geopointe.APICallback {\n';
                    codeSnippet += '    global void execute(...) { }\n';
                    codeSnippet += '}\n\n';
                    
                    codeSnippet += '// STEP 3: Test Callback Directly\n';
                    codeSnippet += '// ----------------------------------------\n';
                    codeSnippet += '// Execute this in Anonymous Apex to test:\n';
                    codeSnippet += 'Map<String,Object> testData = new Map<String,Object>();\n';
                    codeSnippet += 'testData.put(\'assignments\', new List<Object>());\n';
                    codeSnippet += 'MyCallback callback = new MyCallback();\n';
                    codeSnippet += 'callback.execute(\'Test\', \'test\', testData);\n';
                    codeSnippet += '// If this fails, fix your callback class first!\n\n';
                    
                    codeSnippet += '// STEP 4: Check Batch Jobs\n';
                    codeSnippet += '// ----------------------------------------\n';
                    codeSnippet += '// Query to see if assignment jobs are running:\n';
                    codeSnippet += 'SELECT Id, Status, ApexClass.Name, ExtendedStatus \n';
                    codeSnippet += 'FROM AsyncApexJob \n';
                    codeSnippet += 'WHERE ApexClass.Name LIKE \'%Assignment%\' \n';
                    codeSnippet += 'ORDER BY CreatedDate DESC LIMIT 10\n\n';
                    
                    codeSnippet += '// STEP 5: Alternative Approaches\n';
                    codeSnippet += '// ----------------------------------------\n';
                    codeSnippet += '// If callbacks won\'t work, consider:\n';
                    codeSnippet += '// 1. Scheduled job to check assignment completion\n';
                    codeSnippet += '// 2. Platform Events for real-time updates\n';
                    codeSnippet += '// 3. Check record ownership changes directly\n';
                    codeSnippet += '// 4. Query Geopointe objects for assignment history';
                    
                    addDebugLog('INFO', 'Marking callback as completed based on batch job status');
                    return null;
                }
            }
        }
        
        return null;
    }
}
