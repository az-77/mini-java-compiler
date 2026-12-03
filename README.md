# Mini Java Compiler

An academic compiler project developed using Flex, Bison, and C for a subset of the Java programming language.

## Overview

The compiler performs lexical, syntax, and semantic analysis, checks variable declarations, data types, and scopes, and reports errors with line numbers.

## Features

- Lexical Analysis
- Syntax Analysis
- Semantic Analysis
- Symbol Table Management
- Scope Management
- Type Checking
- Error Detection and Reporting
- Operator Precedence and Associativity
- Automated Testing

## Technologies & Tools

![C](https://img.shields.io/badge/C-00599C?style=flat-square&logo=c&logoColor=white)
![Java](https://img.shields.io/badge/Java-ED8B00?style=flat-square)
![Flex](https://img.shields.io/badge/Flex-555555?style=flat-square)
![Bison](https://img.shields.io/badge/Bison-555555?style=flat-square)
![GCC](https://img.shields.io/badge/GCC-A42E2B?style=flat-square)
![MSYS2](https://img.shields.io/badge/MSYS2-333333?style=flat-square)
![VS Code](https://img.shields.io/badge/VS_Code-007ACC?style=flat-square)

## Project Structure

| File / Directory | Description |
|---|---|
| `lexer.l` | Lexical analysis using Flex |
| `parser.y` | Grammar and syntax analysis using Bison |
| `semantic.c` | Semantic analysis and symbol table management |
| `semantic.h` | Semantic analysis declarations |
| `main.c` | Main program and analysis results |
| `build.sh` | Compiler build script |
| `run_tests.sh` | Automated testing script |
| `tests/` | Java test cases |
| `screenshots/` | Compiler execution and test results |

## Requirements

- GCC
- Flex
- Bison
- Bash
- MSYS2 UCRT64 (Windows)

## Build

Run the following command inside the project directory:

```bash
bash build.sh
```

## Usage

### Lexical Analysis

Display tokens, lexemes, and line numbers:

```bash
./mini_java.exe --tokens tests/01_valid.java
```

### Full Analysis

Perform lexical, syntax, and semantic analysis:

```bash
./mini_java.exe --check tests/01_valid.java
```

### Syntax Error Detection

```bash
./mini_java.exe --check tests/05_missing_semicolon.java
```

### Semantic Error Detection

```bash
./mini_java.exe --check tests/07_undeclared.java
```

## Automated Testing

Run all test cases:

```bash
bash run_tests.sh
```

The project was successfully verified using 12 test cases covering valid programs, lexical errors, syntax errors, and semantic errors.

| Test Category | Test Cases |
|---|---:|
| Valid Programs | 2 |
| Lexical Errors | 2 |
| Syntax Errors | 2 |
| Semantic Errors | 6 |
| **Total** | **12** |

## Screenshots

### 1. Compiler Build

Successful compiler build using Flex, Bison, and GCC.

![Build Success](screenshots/01_build_success.png)

### 2. Lexical Analysis

Token classification, lexemes, and line numbers.

![Token List](screenshots/02_lexical_analysis.png)

### 3. Valid Program

Successful lexical, syntax, and semantic analysis with symbol table output.

![Valid Program](screenshots/03_valid_program.png)

### 4. Lexical Error Detection

Detection of invalid characters in the source program.

![Lexical Error](screenshots/04_lexical_error.png)

### 5. Syntax Error Detection

Detection of a missing semicolon.

![Syntax Error](screenshots/05_syntax_error.png)

### 6. Semantic Error Detection

Detection of an undeclared variable.

![Semantic Error](screenshots/06_semantic_error.png)

### 7. Automated Testing Results

Successful verification of all 12 test cases.

![Test Results](screenshots/07_automated_tests.png)

## Limitations

This project supports a limited subset of Java for educational purposes.

It performs lexical, syntax, and semantic analysis but does not execute Java programs or generate machine code.

## Academic Information

- **University:** King Saud University
- **Course:** Programming Languages and Compilers
- **Course Code:** COS 305
- **Semester:** Fall 2026

## Author

**Abdulaziz Sufyani**

[![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github&logoColor=white)](https://github.com/az-77)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=flat-square&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/abdulaziz-sufyani-623151314/)
