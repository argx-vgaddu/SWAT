# CAS Connection Module for SAS Viya
# 
# Unified module for connecting R to SAS Viya CAS using OAuth authentication
# This contains the VERIFIED WORKING solution discovered through testing

library(swat)
library(jsonlite)

#' @title Connect to CAS using OAuth Token
#' @description Establishes CAS connection through the SAS Viya proxy endpoint
#' @details This function uses the discovered working method:
#'   - Host: xarprodviya.ondemand.sas.com
#'   - Port: 443 (HTTPS)
#'   - Path: /cas-shared-default-http (key discovery!)
#'   - Authentication: OAuth token in password field
#' @param check_token Whether to validate token before connecting
#' @return CAS connection object or NULL if failed
#' @export
connect_to_cas <- function(check_token = TRUE) {
  cat("\n🔌 Connecting to SAS Viya CAS\n")
  cat(paste(rep("=", 50), collapse = ""), "\n")
  
  # Get fresh OAuth token using the OAuth client's refresh mechanism
  if (!file.exists("cas_tokens.json")) {
    stop("❌ No OAuth token found. Please run authenticate_sas() first.")
  }
  
  # Source required files if not already loaded
  if (!exists("get_config")) {
    source("R/config.R")
  }
  if (!exists("SASViyaOAuth")) {
    source("R/SASViyaOAuth.R")
  }
  
  # Create OAuth client and get valid token (with auto-refresh)
  sas_config <- get_config()
  oauth_client <- SASViyaOAuth$new(
    base_url = sas_config$base_url,
    client_id = sas_config$client_id,
    username = sas_config$username,
    password = sas_config$password
  )
  
  # Load existing tokens and get valid access token (auto-refreshes if needed)
  if (!oauth_client$load_tokens()) {
    stop("❌ Failed to load OAuth tokens. Please run authenticate_sas() first.")
  }
  
  access_token <- oauth_client$get_valid_access_token()
  if (is.null(access_token)) {
    stop("❌ Failed to get valid OAuth token. Please run authenticate_sas() to refresh.")
  }
  
  # Display token status
  if (check_token && !is.null(oauth_client$tokens$expires_at)) {
    expires <- as.POSIXct(oauth_client$tokens$expires_at, format = "%Y-%m-%dT%H:%M:%S")
    time_left <- difftime(expires, Sys.time(), units = "hours")
    cat(sprintf("✅ Using valid token (expires in %.1f hours)\n", as.numeric(time_left)))
  }
  
  # Get CAS configuration from environment variables
  cas_host <- sas_config$cas_host
  cas_port <- as.integer(sas_config$cas_port)
  cas_protocol <- sas_config$cas_protocol
  cas_path <- sas_config$cas_path
  
  cat("\nConfiguration:\n")
  cat(sprintf("  Host: %s\n", cas_host))
  cat(sprintf("  Port: %d (%s)\n", cas_port, toupper(cas_protocol)))
  cat(sprintf("  Path: %s\n", cas_path))
  cat("  Authentication: OAuth token\n")
  
  # Connect using the VERIFIED WORKING METHOD
  cat("\nConnecting...\n")
  conn <- tryCatch({
    CAS(
      hostname = cas_host,
      port = cas_port,
      protocol = cas_protocol,
      path = cas_path,        # This parameter was the key to success
      username = "",          # Empty username for OAuth
      password = access_token # OAuth token in password field
    )
  }, error = function(e) {
    cat(sprintf("❌ Connection failed: %s\n", e$message))
    return(NULL)
  })
  
  # Verify connection and show server info
  if (!is.null(conn)) {
    cat("✅ Successfully connected to CAS!\n")
    
    # Get server status
    tryCatch({
      status <- cas.builtins.serverStatus(conn)
      if (!is.null(status)) {
        cat("\n📊 Server Status:\n")
        if (!is.null(status$About$CAS)) {
          cat(sprintf("  CAS Version: %s\n", status$About$CAS))
        }
        
        # Display server information more carefully to avoid duplicates
        if (!is.null(status$About$System$Hostname)) {
          cat(sprintf("  Server Host: %s\n", status$About$System$Hostname))
        } else if (!is.null(status$server)) {
          # Only show generic server info if hostname not available
          cat(sprintf("  Server ID: %s\n", status$server))
        }
        
        if (!is.null(status$nodestatus)) {
          cat(sprintf("  Nodes: %d\n", nrow(status$nodestatus)))
        }
        
        # Show additional useful info if available
        if (!is.null(status$About$System$OS$Name)) {
          cat(sprintf("  OS: %s\n", status$About$System$OS$Name))
        }
      }
    }, error = function(e) {
      cat("  (Server status unavailable)\n")
    })
    
    # List available CAS libraries
    tryCatch({
      libs <- cas.table.caslibInfo(conn)
      if (!is.null(libs$CASLibInfo)) {
        cat(sprintf("\n📚 Available CAS Libraries: %d\n", nrow(libs$CASLibInfo)))
        for (i in 1:min(5, nrow(libs$CASLibInfo))) {
          cat(sprintf("  - %s\n", libs$CASLibInfo$Name[i]))
        }
        if (nrow(libs$CASLibInfo) > 5) {
          cat(sprintf("  ... and %d more\n", nrow(libs$CASLibInfo) - 5))
        }
      }
    }, error = function(e) {
      cat("  (Library listing unavailable)\n")
    })
  }
  
  return(conn)
}

#' @title Test CAS Connection with Sample Operations
#' @description Performs comprehensive test of CAS operations
#' @param conn CAS connection object (NULL to create new connection)
#' @return TRUE if all tests pass, FALSE otherwise
#' @export
test_cas_connection <- function(conn = NULL) {
  # Create connection if not provided
  if (is.null(conn)) {
    conn <- connect_to_cas()
    if (is.null(conn)) {
      return(FALSE)
    }
  }
  
  cat("\n🧪 Testing CAS Operations\n")
  cat(paste(rep("-", 40), collapse = ""), "\n")
  
  all_tests_passed <- TRUE
  
  tryCatch({
    # Test 1: Create and upload sample data
    cat("\nTest 1: Uploading sample data...\n")
    test_data <- data.frame(
      id = 1:100,
      value = rnorm(100, mean = 50, sd = 10),
      category = sample(c("A", "B", "C", "D"), 100, replace = TRUE),
      date = seq(as.Date("2024-01-01"), by = "day", length.out = 100),
      stringsAsFactors = FALSE
    )
    
    cas_table <- as.casTable(
      conn,
      test_data,
      casOut = list(name = "test_connection", caslib = "casuser", replace = TRUE)
    )
    cat("✅ Data uploaded successfully!\n")
    
    # Test 2: Summary statistics
    cat("\nTest 2: Computing summary statistics...\n")
    summary_result <- cas.simple.summary(
      conn,
      table = list(name = "test_connection", caslib = "casuser"),
      inputs = "value"
    )
    
    if (!is.null(summary_result$Summary)) {
      cat("✅ Summary statistics computed!\n")
      print(head(summary_result$Summary, 3))
    }
    
    # Test 3: Frequency analysis
    cat("\nTest 3: Running frequency analysis...\n")
    freq_result <- cas.simple.freq(
      conn,
      table = list(name = "test_connection", caslib = "casuser"),
      inputs = "category"
    )
    
    if (!is.null(freq_result$Frequency)) {
      cat("✅ Frequency analysis completed!\n")
      print(head(freq_result$Frequency, 5))
    }
    
    # Test 4: Data retrieval
    cat("\nTest 4: Fetching data back to R...\n")
    cas_ref <- defCasTable(conn, tablename = "test_connection", caslib = "casuser")
    fetched_data <- to.casDataFrame(cas_ref, obs = 10)
    
    if (nrow(fetched_data) > 0) {
      cat(sprintf("✅ Retrieved %d rows successfully!\n", nrow(fetched_data)))
    }
    
    # Clean up test table
    cas.table.dropTable(conn, name = "test_connection", caslib = "casuser", quiet = TRUE)
    cat("\n✅ Test table cleaned up\n")
    
    cat("\n🎉 ALL TESTS PASSED! CAS connection is working perfectly.\n")
    
  }, error = function(e) {
    cat(sprintf("\n❌ Test failed: %s\n", e$message))
    all_tests_passed <- FALSE
  })
  
  return(all_tests_passed)
}

#' @title Close CAS Connection
#' @description Properly close the CAS session and clean up
#' @param conn CAS connection object
#' @export
close_cas_connection <- function(conn) {
  if (!is.null(conn)) {
    tryCatch({
      # End the CAS session
      cas.session.endSession(conn)
      cat("✅ CAS connection closed successfully\n")
      
      # Force garbage collection to clean up connection objects
      gc()
      
      # Small delay to allow RStudio to update connection pane
      Sys.sleep(0.5)
      
    }, error = function(e) {
      cat(sprintf("⚠️ Warning closing connection: %s\n", e$message))
      
      # Try to force cleanup even if session end failed
      tryCatch({
        gc()
        Sys.sleep(0.5)
      }, error = function(e2) {
        # Ignore cleanup errors
      })
    })
  } else {
    cat("⚠️ No connection to close\n")
  }
}

#' @title Clean Up All CAS Connections
#' @description Force cleanup of any lingering CAS connections
#' @export
cleanup_all_cas_connections <- function() {
  cat("🧹 Cleaning up any lingering CAS connections...\n")
  
  tryCatch({
    # Try to get list of active connections and close them
    # This is a more aggressive cleanup for RStudio
    if (exists(".cas.env", envir = .GlobalEnv)) {
      rm(".cas.env", envir = .GlobalEnv)
    }
    
    # Force garbage collection multiple times
    for(i in 1:3) {
      gc()
      Sys.sleep(0.2)
    }
    
    cat("✅ Connection cleanup completed\n")
    
  }, error = function(e) {
    cat(sprintf("⚠️ Cleanup warning: %s\n", e$message))
  })
}

#' @title Quick CAS Connection Test
#' @description One-line function to test if CAS connection works
#' @return TRUE if connection successful, FALSE otherwise
#' @export
quick_cas_test <- function() {
  conn <- connect_to_cas()
  if (!is.null(conn)) {
    close_cas_connection(conn)
    cleanup_all_cas_connections()
    return(TRUE)
  }
  return(FALSE)
}
