# QA Assessment – B&B Booking Platform


## 1. Application and Testing Environment

 API Documentation - [Restful Booker API Documentation](https://restful-booker.herokuapp.com/apidoc/index.html) |
 API Base URL - https://restful-booker.herokuapp.com 
 API Testing Tool - Postman 
 Test Case Management - Microsoft Excel 
 Database Verification - SQL 
 Operating System - Windows 
 Browser - Google Chrome 
 Repository - GitHub 


| Deliverable | Location | Description |
|---|---|---|
| Assessment Report | `report/report.pdf` | Product understanding, test planning, API findings, defect analysis, and test strategy |
| Test Cases | `test-cases/test-cases.xlsx` | Functional test scenarios, expected results, actual results, and execution status |
| Postman Collection | `api/collection.json` | API requests, request bodies, and validation scripts |
| Postman Environment | `api/environment.json` | Sanitised environment variables without secrets |
| SQL Queries | `sql/queries.sql` | SQL queries with explanations for database verification |
| Evidence | `evidence/` | Screenshots, API responses, and SQL execution outputs |
| Automation | `automation/` | Automation scripts and supporting documentation (bonus) |


API testing was performed using Postman and the Restful Booker API.

The following operations were covered:

| API Operation | Method | Purpose |
|---|---|---|
| Authentication | POST | Generate authentication token |
| Create Booking | POST | Create a new booking |
| Get Booking | GET | Retrieve booking details |
| Update Booking | PUT | Update complete booking information |
| Partial Update | PATCH | Update selected booking fields |
| Delete Booking | DELETE | Delete an existing booking |

### API Validation

The API tests included:

- HTTP status code validation.
- Response body and field validation.
- Booking ID generation and reuse across requests.
- Verification of booking data consistency.
- Validation of updated booking details.
- Verification of successful booking deletion.
- GET request validation after deletion to confirm the booking returns `404 Not Found`.

## 2. Walkthrough Video


**Video Link:** [https://drive.google.com/file/d/1XzYrAWa4sCS-H8y1E_McQQXJqute9fkv/view?usp=sharing]

The walkthrough demonstrates the chained API execution booking lifecycle validation, and reproduction of an important functional issue identified during testing.

## 3. AI Tools Usage

AI tools were used to assist with structuring test scenarios, improving documentation, a. Suggested outputs were manually reviewed against the assessment requirements, API documentation, actual application behaviour, and executed test results. All reported observations and test outcomes were based on actual verification.



---

**Prepared as part of the QA Assessment – B&B Booking Platform.**