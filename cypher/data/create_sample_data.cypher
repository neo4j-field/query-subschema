// ============================================================
// FRAUD DETECTION GRAPH - SEED DATA
// 5 Customers, 3-5 Transactions each, 2 Suspicious Session Flows
// ============================================================

// --- COUNTRIES ---
CREATE (uk:Country {code: 'GB', name: 'United Kingdom'})
CREATE (us:Country {code: 'US', name: 'United States'})
CREATE (de:Country {code: 'DE', name: 'Germany'})
CREATE (ng:Country {code: 'NG', name: 'Nigeria'})
CREATE (ru:Country {code: 'RU', name: 'Russia'})

// --- CUSTOMERS ---
CREATE (c1:Customer {
  customerId: 'CUST-001',
  firstName: 'James',
  middleName: 'William',
  lastName: 'Harrison',
  dateOfBirth: '1985-03-15',
  placeOfBirth: 'London',
  countryOfBirth: 'GB'
})

CREATE (c2:Customer {
  customerId: 'CUST-002',
  firstName: 'Sarah',
  middleName: 'Elizabeth',
  lastName: 'Mitchell',
  dateOfBirth: '1990-07-22',
  placeOfBirth: 'Manchester',
  countryOfBirth: 'GB'
})

CREATE (c3:Customer {
  customerId: 'CUST-003',
  firstName: 'Michael',
  middleName: 'David',
  lastName: 'Thompson',
  dateOfBirth: '1978-11-08',
  placeOfBirth: 'Birmingham',
  countryOfBirth: 'GB'
})

CREATE (c4:Customer {
  customerId: 'CUST-004',
  firstName: 'Emma',
  middleName: 'Rose',
  lastName: 'Anderson',
  dateOfBirth: '1995-01-30',
  placeOfBirth: 'Leeds',
  countryOfBirth: 'GB'
})

CREATE (c5:Customer {
  customerId: 'CUST-005',
  firstName: 'Robert',
  middleName: 'James',
  lastName: 'Wilson',
  dateOfBirth: '1982-09-12',
  placeOfBirth: 'Glasgow',
  countryOfBirth: 'GB'
})

// --- CUSTOMER NATIONALITIES ---
CREATE (c1)-[:HAS_NATIONALITY]->(uk)
CREATE (c2)-[:HAS_NATIONALITY]->(uk)
CREATE (c3)-[:HAS_NATIONALITY]->(uk)
CREATE (c4)-[:HAS_NATIONALITY]->(uk)
CREATE (c5)-[:HAS_NATIONALITY]->(uk)

// --- ADDRESSES ---
CREATE (addr1:Address {
  addressLine1: '42 Baker Street',
  addressLine2: 'Flat 3B',
  postTown: 'London',
  postCode: 'NW1 6XE',
  region: 'Greater London',
  latitude: 51.5237,
  longitude: -0.1585,
  createdAt: '2020-01-15T10:30:00Z'
})

CREATE (addr2:Address {
  addressLine1: '15 Oxford Road',
  addressLine2: '',
  postTown: 'Manchester',
  postCode: 'M1 5QA',
  region: 'Greater Manchester',
  latitude: 53.4723,
  longitude: -2.2398,
  createdAt: '2019-06-20T14:00:00Z'
})

CREATE (addr3:Address {
  addressLine1: '88 High Street',
  addressLine2: 'Suite 12',
  postTown: 'Birmingham',
  postCode: 'B2 4ND',
  region: 'West Midlands',
  latitude: 52.4862,
  longitude: -1.8904,
  createdAt: '2018-03-10T09:15:00Z'
})

CREATE (addr4:Address {
  addressLine1: '7 Park Lane',
  addressLine2: '',
  postTown: 'Leeds',
  postCode: 'LS1 2NP',
  region: 'West Yorkshire',
  latitude: 53.7997,
  longitude: -1.5492,
  createdAt: '2021-08-05T11:45:00Z'
})

CREATE (addr5:Address {
  addressLine1: '23 Royal Mile',
  addressLine2: 'Apartment 8',
  postTown: 'Edinburgh',
  postCode: 'EH1 1QB',
  region: 'Scotland',
  latitude: 55.9533,
  longitude: -3.1883,
  createdAt: '2017-12-01T16:30:00Z'
})

// Suspicious new addresses (for change events)
CREATE (addr_sus1:Address {
  addressLine1: '999 Unknown Boulevard',
  addressLine2: 'PO Box 123',
  postTown: 'Lagos',
  postCode: '100001',
  region: 'Lagos State',
  latitude: 6.5244,
  longitude: 3.3792,
  createdAt: '2024-11-15T02:30:00Z'
})

CREATE (addr_sus2:Address {
  addressLine1: '55 Kremlin Way',
  addressLine2: '',
  postTown: 'Moscow',
  postCode: '101000',
  region: 'Central',
  latitude: 55.7558,
  longitude: 37.6173,
  createdAt: '2024-11-20T03:15:00Z'
})

// Address country relationships
CREATE (addr1)-[:LOCATED_IN]->(uk)
CREATE (addr2)-[:LOCATED_IN]->(uk)
CREATE (addr3)-[:LOCATED_IN]->(uk)
CREATE (addr4)-[:LOCATED_IN]->(uk)
CREATE (addr5)-[:LOCATED_IN]->(uk)
CREATE (addr_sus1)-[:LOCATED_IN]->(ng)
CREATE (addr_sus2)-[:LOCATED_IN]->(ru)

// Customer address relationships
CREATE (c1)-[:HAS_ADDRESS {addedAt: '2020-01-15', lastChangedAt: '2020-01-15', isCurrent: 'true'}]->(addr1)
CREATE (c2)-[:HAS_ADDRESS {addedAt: '2019-06-20', lastChangedAt: '2019-06-20', isCurrent: 'true'}]->(addr2)
CREATE (c3)-[:HAS_ADDRESS {addedAt: '2018-03-10', lastChangedAt: '2018-03-10', isCurrent: 'true'}]->(addr3)
CREATE (c4)-[:HAS_ADDRESS {addedAt: '2021-08-05', lastChangedAt: '2021-08-05', isCurrent: 'true'}]->(addr4)
CREATE (c5)-[:HAS_ADDRESS {addedAt: '2017-12-01', lastChangedAt: '2017-12-01', isCurrent: 'true'}]->(addr5)

// --- EMAILS ---
CREATE (email1:Email {address: 'james.harrison@gmail.com', domain: 'gmail.com', createdAt: '2020-01-15T10:30:00Z'})
CREATE (email2:Email {address: 'sarah.mitchell@outlook.com', domain: 'outlook.com', createdAt: '2019-06-20T14:00:00Z'})
CREATE (email3:Email {address: 'mthompson@yahoo.co.uk', domain: 'yahoo.co.uk', createdAt: '2018-03-10T09:15:00Z'})
CREATE (email4:Email {address: 'emma.anderson@protonmail.com', domain: 'protonmail.com', createdAt: '2021-08-05T11:45:00Z'})
CREATE (email5:Email {address: 'rwilson82@hotmail.com', domain: 'hotmail.com', createdAt: '2017-12-01T16:30:00Z'})

// Suspicious new emails
CREATE (email_sus1:Email {address: 'totallylegit123@tempmail.ng', domain: 'tempmail.ng', createdAt: '2024-11-15T02:35:00Z'})
CREATE (email_sus2:Email {address: 'notreallyrobert@yopmail.com', domain: 'yopmail.com', createdAt: '2024-11-20T03:20:00Z'})

CREATE (c1)-[:HAS_EMAIL {since: '2020-01-15'}]->(email1)
CREATE (c2)-[:HAS_EMAIL {since: '2019-06-20'}]->(email2)
CREATE (c3)-[:HAS_EMAIL {since: '2018-03-10'}]->(email3)
CREATE (c4)-[:HAS_EMAIL {since: '2021-08-05'}]->(email4)
CREATE (c5)-[:HAS_EMAIL {since: '2017-12-01'}]->(email5)

// --- PHONES ---
CREATE (phone1:Phone {countryCode: '+44', number: '7700900123', createdAt: '2020-01-15T10:30:00Z'})
CREATE (phone2:Phone {countryCode: '+44', number: '7700900456', createdAt: '2019-06-20T14:00:00Z'})
CREATE (phone3:Phone {countryCode: '+44', number: '7700900789', createdAt: '2018-03-10T09:15:00Z'})
CREATE (phone4:Phone {countryCode: '+44', number: '7700900321', createdAt: '2021-08-05T11:45:00Z'})
CREATE (phone5:Phone {countryCode: '+44', number: '7700900654', createdAt: '2017-12-01T16:30:00Z'})

// Suspicious new phones
CREATE (phone_sus1:Phone {countryCode: '+234', number: '8012345678', createdAt: '2024-11-15T02:32:00Z'})
CREATE (phone_sus2:Phone {countryCode: '+7', number: '9161234567', createdAt: '2024-11-20T03:18:00Z'})

CREATE (c1)-[:HAS_PHONE {since: '2020-01-15'}]->(phone1)
CREATE (c2)-[:HAS_PHONE {since: '2019-06-20'}]->(phone2)
CREATE (c3)-[:HAS_PHONE {since: '2018-03-10'}]->(phone3)
CREATE (c4)-[:HAS_PHONE {since: '2021-08-05'}]->(phone4)
CREATE (c5)-[:HAS_PHONE {since: '2017-12-01'}]->(phone5)

// --- PASSPORTS ---
CREATE (pass1:Passport {
  passportNumber: 'GB123456789',
  nationality: 'British',
  issuingCountry: 'GB',
  issueDate: '2019-05-10',
  expiryDate: '2029-05-09',
  createdAt: '2020-01-15T10:30:00Z'
})

CREATE (pass2:Passport {
  passportNumber: 'GB987654321',
  nationality: 'British',
  issuingCountry: 'GB',
  issueDate: '2020-08-15',
  expiryDate: '2030-08-14',
  createdAt: '2020-08-20T09:00:00Z'
})

CREATE (pass3:Passport {
  passportNumber: 'GB456789123',
  nationality: 'British',
  issuingCountry: 'GB',
  issueDate: '2018-02-20',
  expiryDate: '2028-02-19',
  createdAt: '2018-03-10T09:15:00Z'
})

CREATE (c1)-[:HAS_PASSPORT {verificationStatus: 'VERIFIED', verificationMethod: 'AUTOMATED', verificationDate: '2020-01-15'}]->(pass1)
CREATE (c2)-[:HAS_PASSPORT {verificationStatus: 'VERIFIED', verificationMethod: 'MANUAL', verificationDate: '2020-08-20'}]->(pass2)
CREATE (c3)-[:HAS_PASSPORT {verificationStatus: 'VERIFIED', verificationMethod: 'AUTOMATED', verificationDate: '2018-03-10'}]->(pass3)

// --- DRIVING LICENSES ---
CREATE (dl1:DrivingLicense {
  licenseNumber: 'HARRI803155JW9AB',
  issuingCountry: 'GB',
  issueDate: '2010-03-15',
  expiryDate: '2025-03-14',
  createdAt: '2020-01-15T10:30:00Z'
})

CREATE (dl2:DrivingLicense {
  licenseNumber: 'MITCH907225SE8CD',
  issuingCountry: 'GB',
  issueDate: '2015-07-22',
  expiryDate: '2030-07-21',
  createdAt: '2019-06-20T14:00:00Z'
})

CREATE (c1)-[:HAS_DRIVING_LICENSE {verificationStatus: 'VERIFIED', verificationMethod: 'AUTOMATED', verificationDate: '2020-01-15'}]->(dl1)
CREATE (c2)-[:HAS_DRIVING_LICENSE {verificationStatus: 'VERIFIED', verificationMethod: 'AUTOMATED', verificationDate: '2019-06-20'}]->(dl2)

// --- FACES (Biometric) ---
CREATE (face1:Face {faceId: 'FACE-001', embedding: 'base64_embedding_data_1', createdAt: '2020-01-15T10:35:00Z'})
CREATE (face2:Face {faceId: 'FACE-002', embedding: 'base64_embedding_data_2', createdAt: '2019-06-20T14:05:00Z'})
CREATE (face3:Face {faceId: 'FACE-003', embedding: 'base64_embedding_data_3', createdAt: '2018-03-10T09:20:00Z'})

CREATE (c1)-[:HAS_FACE {verificationStatus: 'VERIFIED', verificationMethod: 'LIVENESS_CHECK', verificationDate: '2020-01-15'}]->(face1)
CREATE (c2)-[:HAS_FACE {verificationStatus: 'VERIFIED', verificationMethod: 'LIVENESS_CHECK', verificationDate: '2019-06-20'}]->(face2)
CREATE (c3)-[:HAS_FACE {verificationStatus: 'VERIFIED', verificationMethod: 'LIVENESS_CHECK', verificationDate: '2018-03-10'}]->(face3)

// --- INTERNAL ACCOUNTS ---
CREATE (acc1:Account:Internal {
  accountNumber: 'GB82WEST12345698765432',
  accountType: 'CURRENT',
  openDate: '2020-01-15',
  suspendedDate: '',
  closedDate: ''
})

CREATE (acc2:Account:Internal {
  accountNumber: 'GB29NWBK60161331926819',
  accountType: 'SAVINGS',
  openDate: '2019-06-20',
  suspendedDate: '',
  closedDate: ''
})

CREATE (acc3:Account:Internal {
  accountNumber: 'GB76LOYD30949301273801',
  accountType: 'CURRENT',
  openDate: '2018-03-10',
  suspendedDate: '',
  closedDate: ''
})

CREATE (acc4:Account:Internal {
  accountNumber: 'GB33BUKB20201555555555',
  accountType: 'CURRENT',
  openDate: '2021-08-05',
  suspendedDate: '',
  closedDate: ''
})

CREATE (acc5:Account:Internal {
  accountNumber: 'GB42HBUK40127612345678',
  accountType: 'SAVINGS',
  openDate: '2017-12-01',
  suspendedDate: '',
  closedDate: ''
})

CREATE (acc1)-[:IS_HOSTED]->(uk)
CREATE (acc2)-[:IS_HOSTED]->(uk)
CREATE (acc3)-[:IS_HOSTED]->(uk)
CREATE (acc4)-[:IS_HOSTED]->(uk)
CREATE (acc5)-[:IS_HOSTED]->(uk)

CREATE (c1)-[:HAS_ACCOUNT {since: '2020-01-15', role: 'PRIMARY'}]->(acc1)
CREATE (c2)-[:HAS_ACCOUNT {since: '2019-06-20', role: 'PRIMARY'}]->(acc2)
CREATE (c3)-[:HAS_ACCOUNT {since: '2018-03-10', role: 'PRIMARY'}]->(acc3)
CREATE (c4)-[:HAS_ACCOUNT {since: '2021-08-05', role: 'PRIMARY'}]->(acc4)
CREATE (c5)-[:HAS_ACCOUNT {since: '2017-12-01', role: 'PRIMARY'}]->(acc5)

// --- EXTERNAL ACCOUNTS (including suspicious high-risk) ---
CREATE (ext1:Account:External {
  accountNumber: 'DE89370400440532013000',
  accountType: 'CURRENT',
  openDate: '2015-01-01',
  suspendedDate: '',
  closedDate: ''
})

CREATE (ext2:Account:External {
  accountNumber: 'US12345678901234567890',
  accountType: 'CHECKING',
  openDate: '2018-06-15',
  suspendedDate: '',
  closedDate: ''
})

// High-risk jurisdiction accounts (suspicious)
CREATE (ext_hr1:Account:External:HighRiskJurisdiction {
  accountNumber: 'NG0012345678901234',
  accountType: 'CURRENT',
  openDate: '2024-11-15',
  suspendedDate: '',
  closedDate: ''
})

CREATE (ext_hr2:Account:External:HighRiskJurisdiction {
  accountNumber: 'RU0198765432109876',
  accountType: 'CURRENT',
  openDate: '2024-11-20',
  suspendedDate: '',
  closedDate: ''
})

CREATE (ext1)-[:IS_HOSTED]->(de)
CREATE (ext2)-[:IS_HOSTED]->(us)
CREATE (ext_hr1)-[:IS_HOSTED]->(ng)
CREATE (ext_hr2)-[:IS_HOSTED]->(ru)

// --- COUNTERPARTIES ---
CREATE (cp1:Counterparty {
  counterpartyId: 'CP-001',
  name: 'Acme Corporation Ltd',
  type: 'BUSINESS',
  registrationNumber: 'UK12345678',
  createdAt: '2019-01-01T00:00:00Z'
})

CREATE (cp2:Counterparty {
  counterpartyId: 'CP-002',
  name: 'Global Trading GmbH',
  type: 'BUSINESS',
  registrationNumber: 'DE987654321',
  createdAt: '2018-06-15T00:00:00Z'
})

CREATE (cp3:Counterparty {
  counterpartyId: 'CP-003',
  name: 'Suspicious Imports LLC',
  type: 'BUSINESS',
  registrationNumber: 'NG999888777',
  createdAt: '2024-11-10T00:00:00Z'
})

CREATE (cp1)-[:HAS_ACCOUNT {since: '2019-01-01'}]->(ext1)
CREATE (cp2)-[:HAS_ACCOUNT {since: '2018-06-15'}]->(ext2)
CREATE (cp3)-[:HAS_ACCOUNT {since: '2024-11-10'}]->(ext_hr1)

CREATE (cp1)-[:HAS_ADDRESS {since: '2019-01-01', isCurrent: 'true'}]->(addr3)
CREATE (cp3)-[:HAS_ADDRESS {since: '2024-11-10', isCurrent: 'true'}]->(addr_sus1)

// --- DEVICES ---
CREATE (dev1:Device {
  deviceId: 'DEV-001',
  deviceType: 'MOBILE',
  userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0) AppleWebKit/605.1.15',
  createdAt: '2020-01-15T10:30:00Z'
})

CREATE (dev2:Device {
  deviceId: 'DEV-002',
  deviceType: 'DESKTOP',
  userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/119.0.0.0',
  createdAt: '2019-06-20T14:00:00Z'
})

CREATE (dev3:Device {
  deviceId: 'DEV-003',
  deviceType: 'MOBILE',
  userAgent: 'Mozilla/5.0 (Linux; Android 14) Chrome/119.0.0.0 Mobile',
  createdAt: '2018-03-10T09:15:00Z'
})

// Suspicious devices (new, never seen before)
CREATE (dev_sus1:Device {
  deviceId: 'DEV-SUS-001',
  deviceType: 'MOBILE',
  userAgent: 'Mozilla/5.0 (Linux; Android 10) AppleWebKit/537.36 Generic/Browser',
  createdAt: '2024-11-15T02:30:00Z'
})

CREATE (dev_sus2:Device {
  deviceId: 'DEV-SUS-002',
  deviceType: 'DESKTOP',
  userAgent: 'Mozilla/5.0 (Windows NT 6.1) AppleWebKit/537.36 Chrome/49.0.0.0',
  createdAt: '2024-11-20T03:15:00Z'
})

CREATE (dev1)-[:USED_BY {lastUsed: '2024-10-01T09:00:00Z'}]->(c1)
CREATE (dev2)-[:USED_BY {lastUsed: '2024-10-15T14:30:00Z'}]->(c2)
CREATE (dev3)-[:USED_BY {lastUsed: '2024-09-20T11:00:00Z'}]->(c3)

// --- IP ADDRESSES & ISPs ---
CREATE (ip1:IP {ipAddress: '86.134.22.101', createdAt: '2024-10-01T09:00:00Z'})
CREATE (ip2:IP {ipAddress: '81.108.45.67', createdAt: '2024-10-15T14:30:00Z'})
CREATE (ip3:IP {ipAddress: '92.238.112.45', createdAt: '2024-09-20T11:00:00Z'})

// Suspicious IPs (from high-risk locations)
CREATE (ip_sus1:IP {ipAddress: '197.210.55.123', createdAt: '2024-11-15T02:30:00Z'})
CREATE (ip_sus2:IP {ipAddress: '95.165.88.201', createdAt: '2024-11-20T03:15:00Z'})

CREATE (isp1:ISP {name: 'BT Internet', createdAt: '2020-01-01T00:00:00Z'})
CREATE (isp2:ISP {name: 'Virgin Media', createdAt: '2020-01-01T00:00:00Z'})
CREATE (isp3:ISP {name: 'MTN Nigeria', createdAt: '2024-11-15T00:00:00Z'})
CREATE (isp4:ISP {name: 'Rostelecom', createdAt: '2024-11-20T00:00:00Z'})

CREATE (loc1:Location {city: 'London', postCode: 'NW1', country: 'GB', latitude: 51.5237, longitude: -0.1585, createdAt: '2024-10-01T09:00:00Z'})
CREATE (loc2:Location {city: 'Manchester', postCode: 'M1', country: 'GB', latitude: 53.4723, longitude: -2.2398, createdAt: '2024-10-15T14:30:00Z'})
CREATE (loc_sus1:Location {city: 'Lagos', postCode: '100001', country: 'NG', latitude: 6.5244, longitude: 3.3792, createdAt: '2024-11-15T02:30:00Z'})
CREATE (loc_sus2:Location {city: 'Moscow', postCode: '101000', country: 'RU', latitude: 55.7558, longitude: 37.6173, createdAt: '2024-11-20T03:15:00Z'})

CREATE (ip1)-[:LOCATED_IN {createdAt: '2024-10-01T09:00:00Z'}]->(loc1)
CREATE (ip2)-[:LOCATED_IN {createdAt: '2024-10-15T14:30:00Z'}]->(loc2)
CREATE (ip_sus1)-[:LOCATED_IN {createdAt: '2024-11-15T02:30:00Z'}]->(loc_sus1)
CREATE (ip_sus2)-[:LOCATED_IN {createdAt: '2024-11-20T03:15:00Z'}]->(loc_sus2)

CREATE (loc1)-[:LOCATED_IN]->(uk)
CREATE (loc2)-[:LOCATED_IN]->(uk)
CREATE (loc_sus1)-[:LOCATED_IN]->(ng)
CREATE (loc_sus2)-[:LOCATED_IN]->(ru)

CREATE (ip1)-[:IS_ALLOCATED_TO {createdAt: '2024-10-01T09:00:00Z'}]->(isp1)
CREATE (ip2)-[:IS_ALLOCATED_TO {createdAt: '2024-10-15T14:30:00Z'}]->(isp2)
CREATE (ip_sus1)-[:IS_ALLOCATED_TO {createdAt: '2024-11-15T02:30:00Z'}]->(isp3)
CREATE (ip_sus2)-[:IS_ALLOCATED_TO {createdAt: '2024-11-20T03:15:00Z'}]->(isp4)

// ============================================================
// NORMAL TRANSACTIONS (3-5 per customer)
// ============================================================

// Customer 1 - James Harrison (CUST-001) Transactions
CREATE (t1_1:Transaction {transactionId: 'TXN-001-001', type: 'DEBIT', amount: 45, currency: 'GBP', date: '2024-09-01', message: 'Tesco Groceries'})
CREATE (t1_2:Transaction {transactionId: 'TXN-001-002', type: 'DEBIT', amount: 120, currency: 'GBP', date: '2024-09-05', message: 'Amazon UK'})
CREATE (t1_3:Transaction {transactionId: 'TXN-001-003', type: 'CREDIT', amount: 2500, currency: 'GBP', date: '2024-09-15', message: 'SALARY - ACME CORP'})
CREATE (t1_4:Transaction {transactionId: 'TXN-001-004', type: 'DEBIT', amount: 850, currency: 'GBP', date: '2024-09-20', message: 'Rent Payment'})
CREATE (t1_5:Transaction {transactionId: 'TXN-001-005', type: 'DEBIT', amount: 35, currency: 'GBP', date: '2024-09-25', message: 'Netflix Subscription'})

CREATE (acc1)-[:PERFORMS]->(t1_1)
CREATE (acc1)-[:PERFORMS]->(t1_2)
CREATE (acc1)-[:PERFORMS]->(t1_3)
CREATE (acc1)-[:PERFORMS]->(t1_4)
CREATE (acc1)-[:PERFORMS]->(t1_5)

// Customer 2 - Sarah Mitchell (CUST-002) Transactions
CREATE (t2_1:Transaction {transactionId: 'TXN-002-001', type: 'DEBIT', amount: 78, currency: 'GBP', date: '2024-09-02', message: 'Sainsburys'})
CREATE (t2_2:Transaction {transactionId: 'TXN-002-002', type: 'CREDIT', amount: 3200, currency: 'GBP', date: '2024-09-15', message: 'SALARY - TECH SOLUTIONS'})
CREATE (t2_3:Transaction {transactionId: 'TXN-002-003', type: 'DEBIT', amount: 250, currency: 'GBP', date: '2024-09-18', message: 'John Lewis'})

CREATE (acc2)-[:PERFORMS]->(t2_1)
CREATE (acc2)-[:PERFORMS]->(t2_2)
CREATE (acc2)-[:PERFORMS]->(t2_3)

// Customer 3 - Michael Thompson (CUST-003) Transactions
CREATE (t3_1:Transaction {transactionId: 'TXN-003-001', type: 'DEBIT', amount: 55, currency: 'GBP', date: '2024-09-03', message: 'Shell Petrol'})
CREATE (t3_2:Transaction {transactionId: 'TXN-003-002', type: 'DEBIT', amount: 180, currency: 'GBP', date: '2024-09-10', message: 'Currys PC World'})
CREATE (t3_3:Transaction {transactionId: 'TXN-003-003', type: 'CREDIT', amount: 4100, currency: 'GBP', date: '2024-09-15', message: 'SALARY - ENGINEERING LTD'})
CREATE (t3_4:Transaction {transactionId: 'TXN-003-004', type: 'DEBIT', amount: 420, currency: 'GBP', date: '2024-09-22', message: 'British Gas'})

CREATE (acc3)-[:PERFORMS]->(t3_1)
CREATE (acc3)-[:PERFORMS]->(t3_2)
CREATE (acc3)-[:PERFORMS]->(t3_3)
CREATE (acc3)-[:PERFORMS]->(t3_4)

// Customer 4 - Emma Anderson (CUST-004) Transactions
CREATE (t4_1:Transaction {transactionId: 'TXN-004-001', type: 'DEBIT', amount: 25, currency: 'GBP', date: '2024-09-04', message: 'Costa Coffee'})
CREATE (t4_2:Transaction {transactionId: 'TXN-004-002', type: 'DEBIT', amount: 95, currency: 'GBP', date: '2024-09-12', message: 'ASOS'})
CREATE (t4_3:Transaction {transactionId: 'TXN-004-003', type: 'CREDIT', amount: 1800, currency: 'GBP', date: '2024-09-15', message: 'SALARY - RETAIL CORP'})
CREATE (t4_4:Transaction {transactionId: 'TXN-004-004', type: 'DEBIT', amount: 650, currency: 'GBP', date: '2024-09-28', message: 'Rent Payment'})
CREATE (t4_5:Transaction {transactionId: 'TXN-004-005', type: 'DEBIT', amount: 40, currency: 'GBP', date: '2024-09-30', message: 'Spotify + Gym'})

CREATE (acc4)-[:PERFORMS]->(t4_1)
CREATE (acc4)-[:PERFORMS]->(t4_2)
CREATE (acc4)-[:PERFORMS]->(t4_3)
CREATE (acc4)-[:PERFORMS]->(t4_4)
CREATE (acc4)-[:PERFORMS]->(t4_5)

// Customer 5 - Robert Wilson (CUST-005) Transactions
CREATE (t5_1:Transaction {transactionId: 'TXN-005-001', type: 'DEBIT', amount: 150, currency: 'GBP', date: '2024-09-05', message: 'M&S Food'})
CREATE (t5_2:Transaction {transactionId: 'TXN-005-002', type: 'CREDIT', amount: 5500, currency: 'GBP', date: '2024-09-15', message: 'SALARY - CONSULTING GROUP'})
CREATE (t5_3:Transaction {transactionId: 'TXN-005-003', type: 'DEBIT', amount: 1200, currency: 'GBP', date: '2024-09-20', message: 'Mortgage Payment'})

CREATE (acc5)-[:PERFORMS]->(t5_1)
CREATE (acc5)-[:PERFORMS]->(t5_2)
CREATE (acc5)-[:PERFORMS]->(t5_3)

// ============================================================
// SUSPICIOUS SESSION FLOW 1 - Account Takeover Pattern
// Customer: James Harrison (CUST-001)
// Pattern: Auth -> Change Phone -> Change Email -> Change Address -> Add External -> Transfer
// ============================================================

CREATE (sess1:Session {
  sessionId: 'SESS-FRAUD-001',
  status: 'COMPLETED',
  createdAt: '2024-11-15T02:30:00Z'
})

// Authentication Event (suspicious - SMS at 2:30 AM)
CREATE (auth1:Authentication:Event {
  eventId: 'EVT-AUTH-001',
  method: 'SMS_OTP',
  status: 'SUCCESS',
  createdAt: '2024-11-15T02:30:15Z'
})

// Change Phone Event
CREATE (chgPhone1:ChangePhone:Event {
  eventId: 'EVT-CHGPHONE-001'
})

// Change Email Event
CREATE (chgEmail1:ChangeEmail:Event {
  eventId: 'EVT-CHGEMAIL-001'
})

// Change Address Event
CREATE (chgAddr1:ChangeAddress:Event {
  eventId: 'EVT-CHGADDR-001'
})

// Add External Account Event
CREATE (addExt1:AddExternalAccount:Event {
  eventId: 'EVT-ADDEXT-001'
})

// Transfer Event
CREATE (transfer1:Transfer:Event {
  eventId: 'EVT-TRANSFER-001'
})

// Suspicious Transaction (large transfer to high-risk jurisdiction)
CREATE (t_fraud1:Transaction {
  transactionId: 'TXN-FRAUD-001',
  type: 'TRANSFER_OUT',
  amount: 9500,
  currency: 'GBP',
  date: '2024-11-15',
  message: 'URGENT BUSINESS PAYMENT'
})

// Movement for the transaction
CREATE (mov1:Movement {
  movementId: 'MOV-001',
  amount: 9500,
  currency: 'GBP',
  description: 'International Transfer',
  status: 'COMPLETED',
  authorisedBy: 'SYSTEM',
  validatedBy: 'AUTO',
  sequenceNumber: 1,
  date: '2024-11-15',
  createdAt: '2024-11-15T02:45:00Z'
})

// Session relationships
CREATE (sess1)-[:SESSION_USES_DEVICE]->(dev_sus1)
CREATE (sess1)-[:USES_IP]->(ip_sus1)
CREATE (sess1)-[:HAS_EVENT]->(auth1)
CREATE (sess1)-[:HAS_AUTHENTICATION]->(auth1)
CREATE (sess1)-[:HAS_CHANGE_PHONE]->(chgPhone1)
CREATE (sess1)-[:HAS_CHANGE_EMAIL]->(chgEmail1)
CREATE (sess1)-[:HAS_CHANGE_ADDRESS]->(chgAddr1)
CREATE (sess1)-[:HAS_ADD_EXTERNAL_ACCOUNT]->(addExt1)
CREATE (sess1)-[:HAS_TRANSFER]->(transfer1)

// Event chain (NEXT relationships)
CREATE (auth1)-[:NEXT]->(chgPhone1)
CREATE (chgPhone1)-[:NEXT]->(chgEmail1)
CREATE (chgEmail1)-[:NEXT]->(chgAddr1)
CREATE (chgAddr1)-[:NEXT]->(addExt1)
CREATE (addExt1)-[:NEXT]->(transfer1)

// Change event details
CREATE (chgPhone1)-[:OLD_ADDRESS]->(phone1)
CREATE (chgPhone1)-[:NEW_ADDRESS]->(phone_sus1)
CREATE (chgEmail1)-[:OLD_ADDRESS]->(email1)
CREATE (chgEmail1)-[:NEW_ADDRESS]->(email_sus1)
CREATE (chgAddr1)-[:OLD_ADDRESS]->(addr1)
CREATE (chgAddr1)-[:NEW_ADDRESS]->(addr_sus1)

// External account and transfer
CREATE (addExt1)-[:ADD_ACCOUNT]->(ext_hr1)
CREATE (transfer1)-[:HAS_TRANSACTION]->(t_fraud1)
CREATE (acc1)-[:PERFORMS]->(t_fraud1)
CREATE (t_fraud1)-[:BENEFITS_TO]->(ext_hr1)
CREATE (t_fraud1)-[:IMPLIED {totalMovements: 1}]->(mov1)

// ============================================================
// SUSPICIOUS SESSION FLOW 2 - Similar Pattern, Different Customer
// Customer: Robert Wilson (CUST-005)
// Pattern: Auth -> Change Phone -> Change Email -> Change Address -> Add External -> Transfer
// ============================================================

CREATE (sess2:Session {
  sessionId: 'SESS-FRAUD-002',
  status: 'COMPLETED',
  createdAt: '2024-11-20T03:15:00Z'
})

// Authentication Event
CREATE (auth2:Authentication:Event {
  eventId: 'EVT-AUTH-002',
  method: 'EMAIL_OTP',
  status: 'SUCCESS',
  createdAt: '2024-11-20T03:15:20Z'
})

// Change Phone Event
CREATE (chgPhone2:ChangePhone:Event {
  eventId: 'EVT-CHGPHONE-002'
})

// Change Email Event
CREATE (chgEmail2:ChangeEmail:Event {
  eventId: 'EVT-CHGEMAIL-002'
})

// Change Address Event
CREATE (chgAddr2:ChangeAddress:Event {
  eventId: 'EVT-CHGADDR-002'
})

// Add External Account Event
CREATE (addExt2:AddExternalAccount:Event {
  eventId: 'EVT-ADDEXT-002'
})

// Transfer Event
CREATE (transfer2:Transfer:Event {
  eventId: 'EVT-TRANSFER-002'
})

// Suspicious Transaction
CREATE (t_fraud2:Transaction {
  transactionId: 'TXN-FRAUD-002',
  type: 'TRANSFER_OUT',
  amount: 15000,
  currency: 'GBP',
  date: '2024-11-20',
  message: 'INVESTMENT OPPORTUNITY'
})

// Movement
CREATE (mov2:Movement {
  movementId: 'MOV-002',
  amount: 15000,
  currency: 'GBP',
  description: 'International Wire Transfer',
  status: 'COMPLETED',
  authorisedBy: 'SYSTEM',
  validatedBy: 'AUTO',
  sequenceNumber: 1,
  date: '2024-11-20',
  createdAt: '2024-11-20T03:35:00Z'
})

// Session relationships
CREATE (sess2)-[:SESSION_USES_DEVICE]->(dev_sus2)
CREATE (sess2)-[:USES_IP]->(ip_sus2)
CREATE (sess2)-[:HAS_EVENT]->(auth2)
CREATE (sess2)-[:HAS_AUTHENTICATION]->(auth2)
CREATE (sess2)-[:HAS_CHANGE_PHONE]->(chgPhone2)
CREATE (sess2)-[:HAS_CHANGE_EMAIL]->(chgEmail2)
CREATE (sess2)-[:HAS_CHANGE_ADDRESS]->(chgAddr2)
CREATE (sess2)-[:HAS_ADD_EXTERNAL_ACCOUNT]->(addExt2)
CREATE (sess2)-[:HAS_TRANSFER]->(transfer2)

// Event chain
CREATE (auth2)-[:NEXT]->(chgPhone2)
CREATE (chgPhone2)-[:NEXT]->(chgEmail2)
CREATE (chgEmail2)-[:NEXT]->(chgAddr2)
CREATE (chgAddr2)-[:NEXT]->(addExt2)
CREATE (addExt2)-[:NEXT]->(transfer2)

// Change event details
CREATE (chgPhone2)-[:OLD_ADDRESS]->(phone5)
CREATE (chgPhone2)-[:NEW_ADDRESS]->(phone_sus2)
CREATE (chgEmail2)-[:OLD_ADDRESS]->(email5)
CREATE (chgEmail2)-[:NEW_ADDRESS]->(email_sus2)
CREATE (chgAddr2)-[:OLD_ADDRESS]->(addr5)
CREATE (chgAddr2)-[:NEW_ADDRESS]->(addr_sus2)

// External account and transfer
CREATE (addExt2)-[:ADD_ACCOUNT]->(ext_hr2)
CREATE (transfer2)-[:HAS_TRANSACTION]->(t_fraud2)
CREATE (acc5)-[:PERFORMS]->(t_fraud2)
CREATE (t_fraud2)-[:BENEFITS_TO]->(ext_hr2)
CREATE (t_fraud2)-[:IMPLIED {totalMovements: 1}]->(mov2)

// ============================================================
// NORMAL SESSION (for comparison) - Customer 2
// ============================================================

CREATE (sess_normal:Session {
  sessionId: 'SESS-NORMAL-001',
  status: 'COMPLETED',
  createdAt: '2024-10-15T14:30:00Z'
})

CREATE (auth_normal:Authentication:Event {
  eventId: 'EVT-AUTH-NORMAL-001',
  method: 'BIOMETRIC',
  status: 'SUCCESS',
  createdAt: '2024-10-15T14:30:05Z'
})

CREATE (sess_normal)-[:SESSION_USES_DEVICE]->(dev2)
CREATE (sess_normal)-[:USES_IP]->(ip2)
CREATE (sess_normal)-[:HAS_EVENT]->(auth_normal)
CREATE (sess_normal)-[:HAS_AUTHENTICATION]->(auth_normal)

// ============================================================
// SUMMARY OF DATA CREATED:
// - 5 Countries (UK, US, DE, NG, RU)
// - 5 Customers with full KYC data
// - 7 Addresses (5 legitimate, 2 suspicious)
// - 7 Emails (5 legitimate, 2 suspicious)  
// - 7 Phones (5 legitimate, 2 suspicious)
// - 3 Passports, 2 Driving Licenses, 3 Faces
// - 5 Internal Accounts, 4 External Accounts (2 high-risk)
// - 3 Counterparties
// - 5 Devices (3 normal, 2 suspicious)
// - 5 IPs with Locations and ISPs
// - 18 Normal Transactions across all customers
// - 2 Fraudulent Transactions
// - 2 Complete Suspicious Session Flows
// - 1 Normal Session for comparison
// ============================================================