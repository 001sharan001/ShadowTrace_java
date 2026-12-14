# 🔍 SHADOWTRACE – Detective Mystery Solving System

A Java-based console application that allows users to investigate mystery cases, manage suspects and clues, and solve mysteries by submitting their answers.

## 📌 Project Overview

**SHADOWTRACE** is a detective mystery-solving system developed using Java and MySQL. It provides an interactive console-based environment where registered detectives can explore mystery cases, examine suspects, review clues, and submit solutions.

The system evaluates submitted answers and automatically updates a case's status to `SOLVED` when the correct answer is submitted.

## ✨ Key Features

- **User Registration:** Create a detective account with username, email, and password.
- **Secure Login:** Authenticate users using password hashing with PBKDF2WithHmacSHA256.
- **Case Management:** Create new mystery cases, view available cases, view case details, and update case status.
- **Suspect Management:** Add and view suspects associated with mystery cases.
- **Clue Management:** Add and view clues associated with specific cases.
- **Solution Management:** Submit answers and view previously submitted solutions.
- **Automatic Case Evaluation:** Correct answers automatically update the case status to `SOLVED`.
- **Case Search:** Search cases by title, description, or category keyword.
- **Difficulty Filter:** Narrow case results to Easy, Medium, or Hard.
- **Personal Case Notes:** Each detective can save, update, and delete a private note for each case.
- **Progress and Leaderboard:** Review saved attempts and compare detective scores.
- **MySQL Database Integration:** Store and retrieve application data using JDBC.

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Java 21 | Core application development |
| JDBC | Database connectivity |
| MySQL 8.0 | Database management |
| Maven | Dependency management and build |
| VS Code | Development environment |
| MySQL Workbench | Database management |

## 🏗️ Project Structure

```text
SHADOWTRACE-CONSOLE/
│
├── .github/
├── .mvn/
├── src/
│   └── main/
│       └── java/
│           └── com/
│               └── shadowtrace/
│                   ├── Main.java
│                   ├── dao/
│                   ├── database/
│                   ├── model/
│                   ├── service/
│                   └── util/
│
├── .gitignore
├── mvnw
├── mvnw.cmd
└── pom.xml
```

### Package Description

- **Main:** Application entry point and console menu.
- **DAO:** Handles database operations.
- **Database:** Manages MySQL connectivity.
- **Model:** Contains application data classes.
- **Service:** Implements application logic and validations.
- **Util:** Contains password hashing utilities.

## 🗄️ Database Design

The application uses a MySQL database named `shadowtrace_db`.

The database stores users, cases, suspects, clues, solutions, submitted evidence, and private case notes.

The SQL setup scripts add the columns and supporting tables required by the application.

## ⚙️ Installation and Setup

### Prerequisites

Install the following:

- JDK 21
- MySQL Server 8.0
- MySQL Workbench 8.0
- Visual Studio Code

### 1. Clone the Repository

```bash
git clone https://github.com/001sharan001/ShadowTrace_java.git
```

### 2. Open the Project

Open the cloned `ShadowTrace_java` folder in VS Code.

### 3. Create the Database

Open MySQL Workbench and execute:

```sql
CREATE DATABASE IF NOT EXISTS shadowtrace_db;
```

Import the project database backup if you have one. Then run these scripts in MySQL Workbench, in this order:

1. `src/main/java/com/shadowtrace/shadowtrace_evaluation_features.sql` — run once to add evaluation columns and the submitted-evidence table.
2. `src/main/java/com/shadowtrace/shadowtrace_newly_added_cases.sql` — adds the cases and creates the private case-notes table.

Both scripts select the `shadowtrace_db` schema.

### 4. Configure Database Connection

The application reads the MySQL password from the `SHADOWTRACE_DB_PASSWORD` environment variable. In the VS Code PowerShell terminal, set it before launching the app:

```powershell
$env:SHADOWTRACE_DB_PASSWORD = "your-mysql-password"
```

Keep your actual database password out of source files and GitHub.

### 5. Compile the Project

Open the VS Code terminal in the project root and execute:

```powershell
.\mvnw.cmd clean compile
```

### 6. Generate the Classpath

```powershell
.\mvnw.cmd dependency:build-classpath "-Dmdep.outputFile=classpath.txt"
```

### 7. Run the Application

```powershell
java -cp "target\classes;$(Get-Content classpath.txt)" com.shadowtrace.Main
```

The SHADOWTRACE console menu will appear.

## 🔐 Security

- User passwords are hashed using `PBKDF2WithHmacSHA256`.
- A random salt is generated for password hashing.
- Password verification is performed against the stored hash.
- PreparedStatement is used for database queries.

## 🧪 Build Check

Compile the project with `.\mvnw.cmd clean compile` before running it.

