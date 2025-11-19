
# **Pharma-Trace: Pharmaceutical Cold Chain Tracker**

**Pharma-Trace** is a blockchain-based cold-chain monitoring system designed to track pharmaceutical batches throughout their journey from manufacturing to final delivery. It ensures product authenticity, temperature compliance, and full traceability across every handling point.
The contract provides tools for registering handlers, creating batch records, logging transit events, and verifying whether a batch has remained within safe temperature and time-validity limits.

---

## **Overview**

Pharma-Trace helps solve a critical challenge in the pharmaceutical supply chain: maintaining product quality during storage and transportation. Temperature-sensitive drugs such as vaccines, insulin, and biologics can lose effectiveness if exposed to improper conditions.

This smart contract ensures:

* **Tamper-proof tracking** of drug batches and scan history
* **Authorized-only updates** to batch and transit logs
* **Temperature compliance monitoring** in real time
* **Full traceability** using hashed product identifiers
* **Automatic validation** of batch freshness based on a defined time window

The system provides transparency for regulators, distributors, and health providers while building trust in product quality.

---

## **Key Features**

### **1. Handler Management**

Only authorized individuals or organizations can interact with pharmaceutical batches.
The contract owner can register handlers with the following attributes:

* Name
* Role
* Security clearance level
* Active status
* Number of handled batches

This ensures accountability and prevents tampering by unauthorized parties.

---

### **2. Batch Initialization**

Authorized handlers can create new batch records with:

* Product hash (unique batch identifier)
* Drug name
* Manufacturer address
* Initial quality rating
* Manufacture date
* Current status

Every batch receives a unique, auto-incremented batch ID.

---

### **3. Transit Event Logging**

Each time a batch changes location or custody, an event log is created that captures:

* Location
* Handler information
* Notes
* Timestamp
* Temperature reading
* Compliance status
* Digital scanner signature

This provides a verifiable history of how the product was handled during transit.

---

### **4. Temperature Compliance**

The contract checks whether temperature readings exceed the allowed threshold.
If a violation occurs, it is recorded in the log for audit and quality control purposes.

---

### **5. Batch Validity Verification**

The contract includes a time-based validity window (default: ~1 year).
Users can verify whether a batch is still within its approved lifecycle by comparing the current block height with its manufacture date.

---

### **6. Read-Only Access for Transparency**

Anyone can fetch:

* Complete batch details
* Compliance validity status

This supports audits, verification by pharmacies, and regulatory inspections.

---

## **Smart Contract Components**

### **State Variables**

* `next-batch-id`: auto-generated batch IDs
* `tracking-active`: enables or pauses all tracking activity
* `max-temp-threshold`: maximum allowable temperature
* `batch-validity-window`: time range in blocks for batch freshness

### **Data Maps**

* **Batch Registry**: core info about each pharmaceutical batch
* **Transit Logs**: detailed record of each transit scan
* **Authorized Handlers**: registry of handlers who can interact with the system

### **Validation**

Internal functions ensure:

* Only active authorized handlers can perform actions
* Input texts meet required length limits
* Temperature and lifecycle constraints are enforced

---

## **Typical Workflow**

1. **Contract owner registers authorized handlers**
2. **Manufacturer initializes a new drug batch**
3. **Every transit checkpoint scans and logs an event**
4. **Temperature readings are evaluated automatically**
5. **Auditors or users fetch batch details or verify compliance**

---

## **Use Cases**

* Vaccine and biologics distribution
* Temperature-controlled supply chains
* Pharmaceutical regulatory audits
* Hospital and pharmacy verification
* Fraud and counterfeit prevention

---

## **Conclusion**

Pharma-Trace provides a reliable, transparent, and tamper-resistant framework for monitoring the pharmaceutical cold chain from origin to destination. By using blockchain, it ensures data integrity, prevents unauthorized manipulation, and gives stakeholders confidence in the safety and quality of every batch.
