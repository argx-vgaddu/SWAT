# SAS Viya CAS Connection - Complete Guide

Clean, unified R implementation for OAuth 2.0 authentication with SAS Viya and CAS operations.

## 🎉 WORKING SOLUTION: CAS Connection with OAuth

**Successfully connected!** After extensive testing, the working method has been identified and the codebase is now clean and ready for production use.

### 🔑 The Key Discovery

The breakthrough was discovering that CAS is accessible through a **proxy endpoint** using the `path` parameter:

```r
conn <- CAS(
  hostname = "xarprodviya.ondemand.sas.com",
  port = 443,
  protocol = "https",
  path = "/cas-shared-default-http",  # ← This was the key!
  username = "",
  password = access_token
)
```

## 🚀 Quick Start (4 Steps)

### 1. Install SWAT Package (Automatic!)
**SWAT is now installed automatically when you load `main.R`!**

```r
# Just load main.R - SWAT will be installed automatically if needed
source("main.R")
```

**Manual installation options** (if needed):
```r
# Option 1: Use the built-in installer
source("main.R")
install_swat_windows()

# Option 2: Direct GitHub install
install.packages("remotes")
remotes::install_github("sassoftware/R-swat")

# Option 3: Binary download
install.packages(
  'https://github.com/sassoftware/R-swat/releases/download/v1.7.0/r-swat-1.7.0-win64-REST-only.tar.gz',
  repos = NULL, type = 'file'
)
```

### 2. Setup Configuration

Create a `.env` file from the template:
```bash
cp env.template .env
```

Edit `.env` with your SAS Viya credentials:
```
SAS_BASE_URL=https://your-sas-viya-server.com
SAS_CLIENT_ID=your-client-id
SAS_USERNAME=your-username
SAS_PASSWORD=your-password
```

### 3. Run Complete Demo
```r
source("demo.R")
run_complete_demo()
```

### 4. Use in Your Code
```r
source("main.R")
conn <- connect_to_cas()
# Your CAS operations here...
close_cas_connection(conn)
```

## 📁 Streamlined Project Structure

```
JES/
├── main.R                 # 🎯 Main entry point - START HERE
├── demo.R                 # 🎪 Complete workflow demonstration
│
├── R/                    # 📦 Core modules
│   ├── cas_connection.R  # 🔌 CAS connection (WORKING SOLUTION)
│   ├── authenticate.R    # 🔑 OAuth authentication
│   ├── SASViyaOAuth.R   # 🏗️ OAuth R6 class
│   ├── config.R         # ⚙️ Configuration management
│   ├── testing.R        # 🧪 Token testing functions
│   ├── helpers.R        # 🛠️ Utility functions
│   └── install_swat.R   # 📥 SWAT installation (auto-called by main.R)
│
├── archive/              # 📦 Archived/specialized files
│   ├── swat_quick_start.R # ⚡ SWAT quick examples
│   ├── setup_env.R       # 🔧 Environment setup
│   ├── run_oauth.R       # 🔐 Quick OAuth authentication
│   ├── test_simple.R     # 🔍 Simple connection test
│   └── README.md         # 📖 Archive documentation
│
├── cas_tokens.json      # 💾 OAuth tokens (auto-generated)
├── .env                 # ⚙️ Configuration (create from template)
└── README.md            # 📖 This complete guide
```

## 🎯 What Each File Does

### Core Files (Use These)
- **`main.R`** - Load this first. Contains all functions you need.
- **`demo.R`** - Complete workflow demo with enhanced features. Great for testing and learning.
- **`R/cas_connection.R`** - The verified working CAS connection method.

### Archive Folder (Specialized/Optional)
- **`archive/setup_env.R`** - Interactive environment setup helper.
- **`archive/run_oauth.R`** - Standalone OAuth authentication script.
- **`archive/test_simple.R`** - Simple connection test (use demo.R quick_demo() instead).
- **`archive/swat_quick_start.R`** - Extended SWAT examples and patterns.

### Configuration
- **`.env`** - Your SAS Viya credentials (create from template).
- **`R/config.R`** - Configuration management functions.

## 📚 Available Functions

### Authentication Functions
- `authenticate_sas()` - OAuth authentication with SAS Viya
- `get_cas_tokens()` - Get tokens with automatic refresh
- `check_token_status()` - Display current token status
- `get_current_token()` - Quick access to current token

### CAS Connection Functions (WORKING SOLUTION)
- `connect_to_cas()` - Connect to CAS using verified working method
- `test_cas_connection()` - Test CAS operations with sample data
- `quick_cas_test()` - Quick connection test
- `close_cas_connection()` - Properly close CAS session

### Demo Functions (Enhanced)
- `run_complete_demo()` - Full workflow from auth to CAS operations
- `quick_demo()` - Quick connection test only
- `run_cas_demo_operations()` - CAS operations demo only

**Enhanced features included:**
- ✓ Sales data analysis examples
- ✓ DATA Step transformations
- ✓ Correlation analysis
- ✓ Group-by operations
- ✓ Comprehensive error handling
- ✓ Automatic SWAT installation (handled by main.R)

### Configuration Functions
- `get_config()` - Read configuration from .env file
- `validate_env_file()` - Validate environment setup

## 🔄 Token Management

The system automatically:
- Saves tokens to `cas_tokens.json` after authentication
- Loads existing tokens on startup
- Refreshes expired tokens automatically
- Validates token expiration before use

## 📝 Usage Examples

### Complete Workflow (Recommended)
```r
# Run the full demo with sample CAS operations
source("demo.R")
run_complete_demo()
```

### Step-by-Step Workflow
```r
# 1. Load all modules
source("main.R")

# 2. Authenticate (if no valid token exists)
authenticate_sas()

# 3. Connect to CAS using the working method
conn <- connect_to_cas()

# 4. Upload and analyze data
sales_data <- data.frame(
  product = sample(c("A", "B", "C"), 100, replace = TRUE),
  sales = runif(100, 100, 1000),
  region = sample(c("North", "South"), 100, replace = TRUE)
)

# Upload to CAS
cas_table <- as.casTable(conn, sales_data, 
  casOut = list(name = "sales", caslib = "casuser", replace = TRUE))

# Run analytics
summary <- cas.simple.summary(conn, 
  table = list(name = "sales", caslib = "casuser"))

# Close connection
close_cas_connection(conn)
```

### Quick Connection Test
```r
source("demo.R")
quick_demo()  # Just test if everything works
```

### Check Token Status
```r
source("main.R")
check_token_status()
# Output:
# ✅ Token file exists: cas_tokens.json
#    - Access Token: eyJhbGciOi...
#    - Expires in: 45.2 minutes
#    - Refresh Token: Available
```

## 🚀 Available CAS Operations

Once connected, you can perform standard CAS operations:

```r
# Upload data
cas_table <- as.casTable(conn, your_data, 
  casOut = list(name = "table_name", caslib = "casuser", replace = TRUE))

# Summary statistics
summary <- cas.simple.summary(conn, 
  table = list(name = "table_name", caslib = "casuser"))

# Frequency analysis
freq <- cas.simple.freq(conn, 
  table = list(name = "table_name", caslib = "casuser"), 
  inputs = "category_column")

# Group-by operations
groupby <- cas.simple.groupBy(conn,
  table = list(name = "table_name", caslib = "casuser"),
  groupBy = "group_column",
  inputs = "numeric_column",
  aggregator = "SUM")

# DATA Step transformations
data_step_code <- "
  data casuser.enhanced_table;
    set casuser.table_name;
    new_variable = existing_var * 2;
    if condition then flag = 1;
    else flag = 0;
  run;
"
cas.dataStep.runCode(conn, code = data_step_code)

# Correlation analysis
corr_result <- cas.simple.correlation(conn,
  table = list(name = "table_name", caslib = "casuser"),
  inputs = c("var1", "var2", "var3"))

# Fetch data back to R
results <- to.casDataFrame(cas_table, obs = 100)
```

## 💡 Tips for Success

1. **Always start with `main.R`** - It loads everything you need.

2. **Use the demo first** - Run `run_complete_demo()` to verify everything works.

3. **The working connection uses these exact parameters:**
   - Host: `xarprodviya.ondemand.sas.com`
   - Port: `443`
   - Protocol: `https`
   - Path: `/cas-shared-default-http` ← **Critical!**

4. **Token management is automatic** - The system handles token refresh.

5. **Always close connections** - Use `close_cas_connection(conn)` when done.

## ✅ Success Verification

Run this to verify everything works:

```r
source("demo.R")
quick_demo()
```

If you see "✅ CAS connection test PASSED!" then you're all set!

## 🧹 Streamlined Codebase

### Files Moved to Archive (Redundant/Specialized)
- `run_oauth.R` - Standalone OAuth script (functionality available in main.R)
- `setup_env.R` - Interactive setup wizard (functionality available in R/config.R)
- `swat_quick_start.R` - Extended examples (core examples in demo.R)
- `test_simple.R` - Simple test (use demo.R quick_demo() instead)

### What Was Streamlined
- ✅ **Automatic SWAT installation** - Now handled seamlessly by main.R
- ✅ Removed redundant SWAT installation code from demo.R
- ✅ Consolidated testing functions into demo.R
- ✅ Moved specialized helpers to archive folder
- ✅ Simplified main workflow to 2 core files (main.R + demo.R)
- ✅ Maintained all functionality while reducing complexity


## 🔧 Troubleshooting

1. **No .env file found**: Copy `env.template` to `.env` and fill in your credentials
2. **Token expired**: Run `authenticate_sas()` to refresh tokens
3. **CAS connection fails**: The working method uses HTTPS port 443 with path `/cas-shared-default-http`
4. **SWAT not installed**: Install from GitHub releases (see installation section above)
5. **File not found errors**: Run scripts from the project root directory

### Common Issues

- **"Connection refused"**: Verify you're using the correct endpoint with `path` parameter
- **"Authentication failed"**: Check if your OAuth token is valid and has CAS permissions
- **"Package not found"**: Make sure SWAT is installed from GitHub, not CRAN

## 📄 Summary

This project provides a clean, streamlined solution for:
- ✅ OAuth 2.0 authentication with SAS Viya
- ✅ CAS connection using the verified working endpoint
- ✅ Complete workflow from authentication to CAS operations
- ✅ Enhanced demo with DATA Step, correlation analysis, and more
- ✅ Streamlined codebase with archived specialized files
- ✅ Comprehensive testing and demonstration scripts
- ✅ Token management and SWAT installation helpers

**Key Features:**
- **Simplified workflow**: Just 2 main files (main.R + demo.R)
- **Archive folder**: Specialized files moved but still available
- **Working CAS connection**: Uses `path` parameter with proxy endpoint `/cas-shared-default-http`
- **Reduced redundancy**: Eliminated duplicate code while maintaining functionality

## 🎉 You're Ready!

The codebase is now clean, organized, and ready for production use. The working solution is thoroughly tested and documented. Happy analyzing! 🚀

## 🤝 Contributing

Feel free to submit issues or enhancement requests for this authentication module.