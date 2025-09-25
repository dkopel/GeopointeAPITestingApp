/**
 * Sample Callback Class for Geopointe Assignment Plan API
 * 
 * This class demonstrates how to implement the geopointe.APICallback interface
 * to handle results from the assignRecords API method.
 * 
 * Usage:
 * 1. Deploy this class or create your own that implements geopointe.APICallback
 * 2. Use the class name when calling geopointe.API.assignRecords()
 * 3. The execute method will be invoked when assignment processing completes
 */
global class SampleAssignmentCallback implements geopointe.APICallback {
    // Static variable to store callback results for UI retrieval
    global static Map<String, Object> lastCallbackResult { get; set; }
    global static DateTime lastCallbackTime { get; set; }
    
    /**
     * Execute method required by geopointe.APICallback interface
     * @param className The name of the class that invoked the callback
     * @param methodName The name of the method that invoked the callback
     * @param resultData Map containing the results of the API call
     */
    global void execute(String className, String methodName, Map<String,Object> resultData) {
        System.debug('========== CALLBACK EXECUTING ==========');
        System.debug('SampleAssignmentCallback.execute() called at: ' + DateTime.now());
        System.debug('Current User: ' + UserInfo.getUserName() + ' (' + UserInfo.getUserId() + ')');
        
        // Store the callback results in static variables
        lastCallbackResult = resultData;
        lastCallbackTime = DateTime.now();
        
        System.debug('Assignment Plan Callback Invoked');
        System.debug('Class: ' + className);
        System.debug('Method: ' + methodName);
        System.debug('Result Data: ' + resultData);
        System.debug('Result Data Type: ' + (resultData != null ? 'Map<String,Object>' : 'null'));
        System.debug('Result Data Keys: ' + (resultData != null ? String.valueOf(resultData.keySet()) : 'null'));
        
        // Generate session ID using same logic as controller
        // This ensures both generate the same ID for the same execution window
        DateTime now = DateTime.now();
        String userIdShort = UserInfo.getUserId().substring(0, 8);
        String timeWindow = now.format('yyyyMMddHHmm'); // Minute precision
        String sessionId = 'CB_' + userIdShort + '_' + timeWindow;
        System.debug('Generated session ID: ' + sessionId);
        
        // Note: This assumes the callback executes within the same minute as the API call
        // For longer-running jobs, you might need to check multiple time windows
        
        // Track statistics and prepare records to insert
        Integer successCount = 0;
        Integer failureCount = 0;
        List<String> errors = new List<String>();
        List<CallbackResult__c> resultsToInsert = new List<CallbackResult__c>();
        
        // Extract results from the Map
        if (resultData != null) {
            // Check for assignment results in the data
            if (resultData.containsKey('assignments')) {
                List<Object> assignments = (List<Object>)resultData.get('assignments');
                
                if (assignments != null) {
                    for (Object assignmentObj : assignments) {
                        Map<String, Object> assignment = (Map<String, Object>)assignmentObj;
                        
                        String status = String.valueOf(assignment.get('status'));
                        String recordId = String.valueOf(assignment.get('recordId'));
                        
                        // Create a CallbackResult__c record for each assignment
                        CallbackResult__c result = new CallbackResult__c();
                        result.RecordId__c = recordId;
                        result.Status__c = status;
                        result.SessionId__c = sessionId;
                        result.ExecutionTime__c = DateTime.now();
                        
                        if (status == 'Success' || status == 'Assigned') {
                            successCount++;
                            
                            result.AssignedUserId__c = String.valueOf(assignment.get('assignedUserId'));
                            result.TerritoryName__c = String.valueOf(assignment.get('territoryName'));
                            
                            // Additional info if available
                            if (assignment.containsKey('distance')) {
                                String distance = String.valueOf(assignment.get('distance'));
                                if (result.TerritoryName__c != null) {
                                    result.TerritoryName__c += ' (' + distance + ')';
                                }
                            }
                            
                            // Log successful assignments
                            System.debug('SUCCESS - Record: ' + recordId + 
                                       ' assigned to User: ' + assignment.get('assignedUserId') +
                                       ' in Territory: ' + assignment.get('territoryName'));
                            
                        } else {
                            failureCount++;
                            String errorMsg = String.valueOf(assignment.get('errorMessage'));
                            errors.add('Record ' + recordId + ': ' + errorMsg);
                            
                            result.ErrorMessage__c = errorMsg;
                            
                            // Log failures
                            System.debug('FAILED - Record: ' + recordId + 
                                       ' Error: ' + errorMsg);
                        }
                        
                        resultsToInsert.add(result);
                    }
                }
            }
            
            // Also check for any overall errors
            if (resultData.containsKey('errors')) {
                List<Object> errorList = (List<Object>)resultData.get('errors');
                if (errorList != null) {
                    for (Object error : errorList) {
                        errors.add(String.valueOf(error));
                    }
                }
            }
        }
        
        // Summary logging
        System.debug('Assignment Plan Complete:');
        System.debug('- Successful Assignments: ' + successCount);
        System.debug('- Failed Assignments: ' + failureCount);
        
        if (!errors.isEmpty()) {
            System.debug('Errors encountered:');
            for (String error : errors) {
                System.debug('- ' + error);
            }
        }
        
        // Insert callback results to custom object
        if (!resultsToInsert.isEmpty()) {
            try {
                System.debug('Attempting to insert ' + resultsToInsert.size() + ' callback result records');
                System.debug('First record: ' + resultsToInsert[0]);
                
                insert resultsToInsert;
                
                System.debug('Successfully inserted ' + resultsToInsert.size() + ' callback result records');
                System.debug('Session ID for retrieval: ' + sessionId);
                
                // Verify insertion
                Integer count = [SELECT COUNT() FROM CallbackResult__c WHERE SessionId__c = :sessionId];
                System.debug('Verified ' + count + ' records with session ID: ' + sessionId);
                
            } catch (Exception e) {
                System.debug('ERROR: Failed to insert callback results: ' + e.getMessage());
                System.debug('Stack trace: ' + e.getStackTraceString());
                System.debug('Object might not be deployed. Check if CallbackResult__c exists.');
            }
        } else {
            System.debug('WARNING: No results to insert - resultsToInsert is empty');
            System.debug('This could mean no assignments were found in the result data');
        }
        
        // Optional: Send email notification
        // sendCompletionEmail(successCount, failureCount, errors);
        
        // Optional: Create a custom object record to track execution
        // createAssignmentLog(results, successCount, failureCount);
    }
    
    /**
     * Example helper method to update record ownership
     * Uncomment and modify based on your requirements
     */
    /*
    private void updateRecordOwner(Id recordId, Id newOwnerId) {
        try {
            // Determine object type and update owner
            String objectType = recordId.getSObjectType().getDescribe().getName();
            
            if (objectType == 'Account') {
                Account acc = new Account(Id = recordId, OwnerId = newOwnerId);
                update acc;
            } else if (objectType == 'Lead') {
                Lead lead = new Lead(Id = recordId, OwnerId = newOwnerId);
                update lead;
            }
            // Add other object types as needed
            
        } catch (Exception e) {
            System.debug('Error updating record owner: ' + e.getMessage());
        }
    }
    */
    
    /**
     * Example helper method to send completion email
     * Uncomment and modify based on your requirements
     */
    /*
    private void sendCompletionEmail(Integer successCount, Integer failureCount, List<String> errors) {
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        
        email.setToAddresses(new List<String>{UserInfo.getUserEmail()});
        email.setSubject('Geopointe Assignment Plan Execution Complete');
        
        String body = 'Assignment Plan execution has completed.\n\n';
        body += 'Results:\n';
        body += '- Successful Assignments: ' + successCount + '\n';
        body += '- Failed Assignments: ' + failureCount + '\n';
        
        if (!errors.isEmpty()) {
            body += '\nErrors:\n';
            for (String error : errors) {
                body += '- ' + error + '\n';
            }
        }
        
        email.setPlainTextBody(body);
        
        try {
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{email});
        } catch (Exception e) {
            System.debug('Error sending email: ' + e.getMessage());
        }
    }
    */
}
