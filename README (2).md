# 🏠 BLOCKRENT – Blockchain-Based Rental & Lease Management System

## 📌 Project Overview

**BLOCKRENT** is a blockchain-enabled web application designed to provide a secure, transparent, and automated rental management system for tenants, property owners, and administrators.

Traditional rental systems often rely on manual paperwork and centralized records, which can lead to disputes, delays, and unauthorized data changes. BLOCKRENT uses blockchain technology to improve the integrity, traceability, and transparency of important rental transactions.

## 🚀 Features

### 👤 Tenant Module
- Register and log in
- Search and view available properties
- Submit rental or lease requests
- Digitally sign rental agreements
- Make payments and track agreement status
- Request agreement renewal or termination
- View blockchain verification records

### 🏢 Owner Module
- Register (admin approval required)
- Add and update property details
- Publish properties for rent or lease
- Approve or reject tenant requests
- Digitally sign rental agreements
- Monitor payment status
- Manage renewals, settlements, and refunds

### 🛠️ Admin Module
- Review and approve or reject owner registrations
- Monitor property listings and system activities
- Monitor agreements and payments
- Audit blockchain records

## 🔗 Technologies Used

| Category | Technology |
|---|---|
| Frontend | HTML, CSS, JavaScript, Bootstrap |
| Backend | Java (JSP and Servlets) |
| Database | MySQL |
| Blockchain | Ganache (private Ethereum development network) |
| IDE | Eclipse |
| Operating System | Windows |

## ⚙️ System Architecture

BLOCKRENT uses a web application architecture with the following main layers:

1. **Presentation Layer** – Web interface used by tenants, owners, and administrators.
2. **Application Layer** – Java-based business logic, authentication, agreement management, and payment workflows.
3. **Blockchain Layer** – Stores cryptographic hashes and transaction references for important rental activities.

The MySQL database stores application data, while blockchain records support verification and traceability of selected transactions.

## 🔄 Workflow

1. A tenant or owner registers and logs in.
2. An owner registration is reviewed by the admin.
3. An approved owner lists a property.
4. A tenant searches for a property and submits a rental request.
5. The owner approves or rejects the request.
6. If approved, the system generates a rental agreement.
7. The tenant and owner digitally sign the agreement.
8. The agreement hash is recorded on the blockchain.
9. The tenant makes a payment and the payment status is tracked.
10. The agreement can later be renewed or terminated.

## 🔐 Blockchain Integration

The project uses **Ganache** as a local Ethereum blockchain development environment.

Blockchain records are used for important rental activities, including:
- Rental agreement hashes
- Transaction references
- Agreement termination records

Recording cryptographic hashes on the blockchain helps detect changes to the corresponding off-chain documents and supports transaction traceability.

## 💻 Installation and Setup

### Prerequisites

- Java Development Kit (JDK 8 or above)
- Eclipse IDE
- MySQL Server
- Apache Tomcat
- Ganache

### Setup

1. **Clone this repository**

   ```bash
   git clone https://github.com/<your-username>/<your-repository-name>.git
   ```

2. **Import the project into Eclipse**

   Use **File → Import → Existing Projects into Workspace** and select the cloned project directory. If the repository contains a WAR or Maven/Gradle project instead, follow the corresponding import option.

3. **Configure MySQL**

   - Start MySQL Server.
   - Create the database required by the application.
   - Update the database connection URL, username, and password in the project's configuration.
   - If a database schema or SQL script is included in the repository, import it before running the application.

4. **Start Ganache**

   - Open Ganache and start the local Ethereum workspace.
   - Confirm that the RPC endpoint and port match the values configured in the application (the report uses `http://127.0.0.1:7545`).

5. **Configure and start Apache Tomcat**

   Add the project to your Tomcat server in Eclipse and start the server.

6. **Open the application**

   Visit the local URL shown in the Tomcat console, typically:

   ```text
   http://localhost:8080/<project-context-path>
   ```

> **Note:** Update the repository URL, database settings, blockchain endpoint, contract address, and other environment-specific configuration values before running the project. Never commit real passwords, private keys, or other secrets to GitHub.

## 📊 Benefits

- Improves integrity and traceability of rental records
- Reduces reliance on paper-based agreements
- Provides a shared workflow for tenants, owners, and administrators
- Supports verification of agreement records
- Helps reduce disputes caused by unauthorized document changes

## 🔮 Future Enhancements

- Greater smart contract automation
- Dedicated mobile application
- Integration with a real-time payment gateway
- Government property-record verification
- Support for additional blockchain networks

## 👨‍💻 Project Team

- Shaik Mohammad Shareef
- **U Rushindra Kumar Reddy**
- R Vignesh Reddy

## 🎓 Academic Project

Developed as a Bachelor of Engineering (Computer Science and Engineering) final-year project at **R. M. K. College of Engineering and Technology**.

## 📄 License

This project is intended for academic and educational purposes. No formal open-source license is specified.

## 🤝 Contributions

Suggestions and improvements are welcome. Feel free to fork the repository and submit a pull request.
