#!/usr/bin/env Rscript

# SAS Viya OAuth 2.0 Authentication and CAS Connection
# 
# Clean, unified entry point for SAS Viya OAuth authentication and CAS operations

# Load required libraries
library(httr)
library(jsonlite)
library(lubridate)
library(R6)

# Check and install SWAT if needed
source("R/install_swat.R")
ensure_swat_installed()

# Source core modules
source("R/SASViyaOAuth.R")     # OAuth R6 class
source("R/config.R")           # Configuration functions
source("R/testing.R")          # Testing functions
source("R/helpers.R")          # Helper functions
source("R/authenticate.R")     # Main authentication function
source("R/cas_connection.R")   # CAS connection (WORKING SOLUTION)

# Run main authentication function if script is executed directly
if (!interactive()) {
  oauth_client <- authenticate_sas()
}

# Print available functions for interactive use
if (interactive()) {
  cat("🚀 SAS Viya OAuth Authentication & CAS Connection\n")
  cat(paste(rep("=", 55), collapse = ""), "\n")
  
  # Show SWAT status
  if (requireNamespace("swat", quietly = TRUE)) {
    cat(sprintf("✅ SWAT Package: Installed (v%s)\n", packageVersion("swat")))
  } else {
    cat("⚠️ SWAT Package: Not installed (will auto-install when needed)\n")
  }
  
  cat("\nAuthentication Functions:\n")
  cat("  • authenticate_sas()    - OAuth authentication with SAS Viya\n")
  cat("  • get_cas_tokens()      - Get tokens with auto-refresh\n")
  cat("  • get_current_token()   - Get valid access token (auto-refreshes)\n")
  cat("  • check_token_status()  - Check current token status\n")
  cat("\nCAS Connection Functions:\n")
  cat("  • connect_to_cas()      - Connect to CAS (VERIFIED WORKING)\n")
  cat("  • test_cas_connection() - Test CAS with sample operations\n")
  cat("  • quick_cas_test()      - Quick connection test\n")
  cat("  • close_cas_connection()- Properly close CAS session\n")
  cat("  • cleanup_all_cas_connections() - Force cleanup lingering connections\n")
  cat("\nSWAT Installation Functions:\n")
  cat("  • ensure_swat_installed() - Auto-install SWAT if needed\n")
  cat("  • install_swat_windows()  - Manual SWAT installation with options\n")
  cat(paste(rep("=", 55), collapse = ""), "\n")
  cat("Quick Start:\n")
  cat("  1. authenticate_sas()   # Get OAuth token\n")
  cat("  2. conn <- connect_to_cas()  # Connect to CAS\n")
  cat("  3. test_cas_connection(conn) # Test operations\n")
}
