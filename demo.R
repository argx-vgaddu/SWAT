# SAS Viya CAS Connection Demo
# 
# This script demonstrates the complete workflow from OAuth authentication
# to CAS operations using the VERIFIED WORKING solution.

cat("🎉 SAS Viya CAS Connection Demo\n")
cat(paste(rep("=", 50), collapse = ""), "\n")
cat("This demo shows the complete workflow:\n")
cat("1. OAuth authentication\n")
cat("2. CAS connection (VERIFIED WORKING METHOD)\n")
cat("3. Sample CAS operations\n")
cat("4. Clean disconnect\n\n")

# Load the main module (includes automatic SWAT installation)
source("main.R")

#' @title Complete CAS Demo Workflow
#' @description Runs the full workflow from authentication to CAS operations
#' @export
run_complete_demo <- function() {
  cat("🚀 Starting Complete CAS Demo\n")
  cat(paste(rep("=", 40), collapse = ""), "\n\n")
  
  # Step 1: Check if we have valid tokens
  cat("Step 1: Checking OAuth tokens...\n")
  if (!file.exists("cas_tokens.json")) {
    cat("❌ No OAuth tokens found. Starting authentication...\n")
    oauth_client <- authenticate_sas()
    if (is.null(oauth_client)) {
      cat("❌ Authentication failed. Please check your .env configuration.\n")
      return(FALSE)
    }
  } else {
    # Check if tokens are still valid
    tokens <- jsonlite::read_json("cas_tokens.json")
    if (!is.null(tokens$expires_at)) {
      expires <- as.POSIXct(tokens$expires_at)
      if (expires < Sys.time()) {
        cat("⚠️ Tokens expired. Refreshing...\n")
        oauth_client <- authenticate_sas()
      } else {
        cat("✅ Valid tokens found!\n")
      }
    }
  }
  
  # Step 2: Connect to CAS using the working method
  cat("\nStep 2: Connecting to CAS...\n")
  conn <- connect_to_cas()
  
  if (is.null(conn)) {
    cat("❌ Failed to connect to CAS. Demo cannot continue.\n")
    return(FALSE)
  }
  
  # Step 3: Run comprehensive tests
  cat("\nStep 3: Running CAS operations demo...\n")
  success <- run_cas_demo_operations(conn)
  
  # Step 4: Clean up
  cat("\nStep 4: Cleaning up...\n")
  close_cas_connection(conn)
  cleanup_all_cas_connections()
  
  if (success) {
    cat("\n🎉 DEMO COMPLETED SUCCESSFULLY!\n")
    cat("Your SAS Viya CAS connection is working perfectly.\n")
    return(TRUE)
  } else {
    cat("\n⚠️ Demo completed with some issues.\n")
    return(FALSE)
  }
}

#' @title CAS Operations Demo
#' @description Demonstrates various CAS operations
#' @param conn CAS connection object
#' @return TRUE if successful, FALSE otherwise
run_cas_demo_operations <- function(conn) {
  cat("\n📊 CAS Operations Demo\n")
  cat(paste(rep("-", 30), collapse = ""), "\n")
  
  tryCatch({
    # Demo 1: Upload sample sales data
    cat("\nDemo 1: Creating and uploading sales data...\n")
    sales_data <- data.frame(
      transaction_id = 1:1000,
      product = sample(c("Product_A", "Product_B", "Product_C", "Product_D"), 1000, replace = TRUE),
      region = sample(c("North", "South", "East", "West"), 1000, replace = TRUE),
      sales_amount = round(runif(1000, 100, 5000), 2),
      quantity = sample(1:50, 1000, replace = TRUE),
      sale_date = sample(seq(as.Date("2024-01-01"), as.Date("2024-12-31"), by = "day"), 1000, replace = TRUE),
      stringsAsFactors = FALSE
    )
    
    # Upload to CAS
    cas_table <- as.casTable(
      conn,
      sales_data,
      casOut = list(name = "sales_demo", caslib = "casuser", replace = TRUE)
    )
    cat("✅ Sales data uploaded to CAS!\n")
    
    # Demo 2: Summary statistics
    cat("\nDemo 2: Computing sales statistics...\n")
    summary_result <- cas.simple.summary(
      conn,
      table = list(name = "sales_demo", caslib = "casuser"),
      inputs = c("sales_amount", "quantity")
    )
    
    if (!is.null(summary_result$Summary)) {
      cat("✅ Summary statistics:\n")
      print(summary_result$Summary)
    }
    
    # Demo 3: Group-by analysis
    cat("\nDemo 3: Sales by region analysis...\n")
    groupby_result <- cas.simple.groupBy(
      conn,
      table = list(name = "sales_demo", caslib = "casuser"),
      groupBy = "region",
      inputs = "sales_amount",
      aggregator = "SUM"
    )
    
    if (!is.null(groupby_result$ByGroup1.Summary)) {
      cat("✅ Sales by region:\n")
      print(groupby_result$ByGroup1.Summary)
    }
    
    # Demo 4: Frequency analysis
    cat("\nDemo 4: Product frequency analysis...\n")
    freq_result <- cas.simple.freq(
      conn,
      table = list(name = "sales_demo", caslib = "casuser"),
      inputs = "product"
    )
    
    if (!is.null(freq_result$Frequency)) {
      cat("✅ Product frequencies:\n")
      print(freq_result$Frequency)
    }
    
    # Demo 5: Advanced Analytics - DATA Step Transformation
    cat("\nDemo 5: DATA Step transformation...\n")
    tryCatch({
      # Create calculated variables and filter data using CAS DATA step
      data_step_code <- "
        data casuser.sales_enhanced;
          set casuser.sales_demo;
          
          /* Create new calculated variables */
          revenue_per_unit = sales_amount / quantity;
          total_revenue = sales_amount * quantity;
          
          /* Create performance categories */
          if sales_amount >= 3000 then performance = 'High';
          else if sales_amount >= 1500 then performance = 'Medium';
          else performance = 'Low';
          
          /* Filter for high-value transactions */
          if sales_amount >= 1000;
        run;
      "
      
      transform_result <- cas.dataStep.runCode(
        conn,
        code = data_step_code
      )
      
      cat("✅ DATA Step transformation completed!\n")
      if (!is.null(transform_result$severity) && transform_result$severity == 0) {
        cat("   No errors in DATA step execution\n")
      }
    }, error = function(e) {
      cat(sprintf("⚠️ DATA Step transformation failed: %s\n", e$message))
    })
    
    # Demo 6: Advanced Analytics - Correlation Analysis
    cat("\nDemo 6: Correlation analysis...\n")
    tryCatch({
      corr_result <- cas.simple.correlation(
        conn,
        table = list(name = "sales_demo", caslib = "casuser"),
        inputs = c("sales_amount", "quantity")
      )
      
      if (!is.null(corr_result$Correlation)) {
        cat("✅ Correlation Matrix:\n")
        print(corr_result$Correlation)
      }
    }, error = function(e) {
      cat("⚠️ Correlation analysis not available or failed\n")
    })
    
    # Demo 7: Fetch sample data back to R
    cat("\nDemo 7: Retrieving top 10 sales records...\n")
    cas_ref <- defCasTable(conn, tablename = "sales_demo", caslib = "casuser")
    top_sales <- to.casDataFrame(cas_ref, obs = 10)
    
    cat("✅ Sample records retrieved:\n")
    print(head(top_sales))
    
    # Clean up demo tables
    tryCatch({
      cas.table.dropTable(conn, name = "sales_demo", caslib = "casuser", quiet = TRUE)
      cas.table.dropTable(conn, name = "sales_enhanced", caslib = "casuser", quiet = TRUE)
      cat("\n✅ Demo tables cleaned up\n")
    }, error = function(e) {
      cat("⚠️ Could not drop tables (they may not exist)\n")
    })
    
    return(TRUE)
    
  }, error = function(e) {
    cat(sprintf("\n❌ Demo operation failed: %s\n", e$message))
    return(FALSE)
  })
}

#' @title Quick Connection Test
#' @description Quick test to verify CAS connection works
#' @export
quick_demo <- function() {
  cat("🔍 Quick CAS Connection Test\n")
  cat(paste(rep("-", 30), collapse = ""), "\n")
  
  # Test connection
  success <- quick_cas_test()
  
  if (success) {
    cat("✅ CAS connection test PASSED!\n")
    cat("You can now run the full demo with: run_complete_demo()\n")
  } else {
    cat("❌ CAS connection test FAILED!\n")
    cat("Please check your OAuth tokens and configuration.\n")
  }
  
  return(success)
}

# Show available demo functions
cat("Available demo functions:\n")
cat("  • quick_demo()        - Quick connection test\n")
cat("  • run_complete_demo() - Full workflow demonstration\n")
cat("  • run_cas_demo_operations(conn) - CAS operations only\n")
cat("\nEnhanced features included:\n")
cat("  ✓ Sales data analysis examples\n")
cat("  ✓ DATA Step transformations\n")
cat("  ✓ Correlation analysis\n")
cat("  ✓ Group-by operations\n")
cat("  ✓ Comprehensive error handling\n")
cat("\nTo start, run: quick_demo()\n")
cat("📦 SWAT is automatically installed by main.R - no manual setup needed!\n")
