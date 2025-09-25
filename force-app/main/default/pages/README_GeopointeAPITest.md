# Geopointe API Testing Framework

This testing framework allows you to test and debug Geopointe managed package API methods through a user-friendly Visualforce interface.

## Components

### 1. GeopointeAPIDetailController.cls
The Apex controller that handles all API calls and data processing.

### 2. GeopointeAPITest.page
A Visualforce page with a modern UI for testing API methods and viewing results.

## Features

- **Interactive Testing Interface**: Select API methods and input parameters through a clean UI
- **Real-time Debug Logs**: Color-coded debug logs show execution details
- **Result Summary**: Human-readable summaries of API responses
- **Raw JSON Display**: Complete API response data in formatted JSON
- **Error Handling**: Detailed error messages and stack traces for troubleshooting

## Setup Instructions

### Option 1: With Geopointe Package Installed

1. Ensure the Geopointe managed package is installed in your org
2. Edit `GeopointeAPIDetailController.cls`:
   - Search for "OPTION 1" comments
   - Uncomment the direct API calls
   - Comment out the "OPTION 2" simulation code
3. Deploy the files to your Salesforce org
4. Navigate to `/apex/GeopointeAPITest`

### Option 2: Testing Without Geopointe Package

The controller is pre-configured to work without the Geopointe package by using simulated responses. This allows you to:
- Test the UI and workflow
- Understand the expected data structures
- Develop integration logic before having access to the actual package

Simply deploy as-is and the controller will use simulated data.

## Available API Methods

1. **Dataset Detail** - Retrieves detailed information about a specific dataset
2. **Radial Search (Dataset)** - Searches for records within a radius in a specific dataset
3. **Radial Search (Map Object)** - Searches any mappable Salesforce object within a radius
4. **Get Dataset Record By ID** - Retrieves a specific record from a dataset
5. **Dataset Query** - Performs geographic queries using coordinates
6. **Assignment Plan** - (Placeholder - requires implementation based on API docs)
7. **Route Optimization** - (Placeholder - requires implementation based on API docs)

## Usage Guide

1. **Select an API Method**: Choose from the dropdown menu
2. **Enter Parameters**: Fill in the required fields (form updates based on selected method)
3. **Execute Test**: Click the "Execute Test" button
4. **Review Results**:
   - Debug logs show execution flow
   - Summary provides key information
   - Raw data shows complete JSON response

## Troubleshooting

### Common Issues

1. **"Variable does not exist" errors**: The Geopointe package is not installed or accessible
2. **"Invalid type" errors**: The namespace or API signatures may have changed
3. **No results returned**: Check that you have valid record IDs and dataset IDs

### Debug Tips

- Check the debug logs section for detailed execution information
- Review the error section for stack traces
- Verify your input parameters are correct
- Ensure you have proper permissions for the Geopointe objects

## Customization

To add new API methods:
1. Add the method to `getApiMethods()` in the controller
2. Create a test method following the existing pattern
3. Add parameter fields to the Visualforce page as needed
4. Update the parameter panel visibility rules

## Support

For issues with:
- **This testing framework**: Review the code comments and this README
- **Geopointe API**: Consult the official Geopointe documentation at https://customers.geopointe.com/
- **Salesforce deployment**: Check Salesforce deployment logs and permissions
