# Token Validation Functions
# 
# Functions for validating OAuth tokens during authentication process
# CAS connection testing is handled by R/cas_connection.R

#' @title Test Token with CAS REST API
#' @description Test if the access token works with CAS REST API endpoints
#' @param access_token The access token to test
#' @param base_url Base URL of the SAS Viya server
#' @return TRUE if token works with CAS, FALSE otherwise
#' @import httr
#' @import jsonlite
#' @export
test_token_with_cas_rest <- function(access_token, base_url) {
  cat("\n🧪 Testing access token with CAS REST API...\n")
  
  # Try different possible CAS REST API endpoints
  cas_endpoints <- c(
    paste0(base_url, "/cas-shared-default-http/cas/sessions"),
    paste0(base_url, "/casManagement/servers"),
    paste0(base_url, "/casProxy/cas/sessions")
  )
  
  for (endpoint in cas_endpoints) {
    cat(sprintf("🔍 Trying endpoint: %s\n", endpoint))
    
    tryCatch({
      # First try to GET sessions to check access
      response <- GET(
        url = endpoint,
        add_headers(
          Authorization = paste("Bearer", access_token),
          Accept = "application/json"
        ),
        timeout(10)
      )
      
      status <- status_code(response)
      
      if (status == 200) {
        cat("✅ CAS REST API access confirmed!\n")
        cat("   Token has CAS/SWAT privileges via REST.\n")
        
        # Try to get more details
        content_data <- content(response, "text", encoding = "UTF-8")
        
        # Parse if it's JSON
        if (grepl("^\\{|^\\[", content_data)) {
          parsed_data <- fromJSON(content_data)
          if (!is.null(parsed_data$count)) {
            cat(sprintf("📊 Active CAS sessions: %d\n", parsed_data$count))
          }
        }
        
        return(TRUE)
      } else if (status == 404) {
        next  # Try next endpoint
      } else if (status == 403) {
        cat("⚠️ Token is valid but lacks CAS permissions.\n")
        return(FALSE)
      } else if (status == 401) {
        cat("❌ Token is not authorized for CAS access.\n")
        return(FALSE)
      }
    }, error = function(e) {
      # Silently continue to next endpoint
    })
  }
  
  cat("⚠️ Could not verify CAS access through REST API.\n")
  cat("   CAS might be configured differently on your system.\n")
  return(FALSE)
}

#' @title Test Standard REST API
#' @description Test token with standard REST API endpoints
#' @param access_token The access token to test
#' @param base_url Base URL of the SAS Viya server
#' @return TRUE if token works, FALSE otherwise
#' @import httr
#' @export
test_standard_rest_api <- function(access_token, base_url) {
  cat("\n🔄 Testing with standard REST API...\n")
  test_endpoint <- paste0(base_url, "/compute/contexts")
  
  tryCatch({
    response <- GET(
      url = test_endpoint,
      add_headers(Authorization = paste("Bearer", access_token)),
      timeout(30)
    )
    
    status <- status_code(response)
    
    if (status == 200) {
      cat("✅ REST API token test successful!\n")
      return(TRUE)
    } else if (status == 403) {
      cat("⚠️ Token is valid but has limited REST API permissions\n")
      return(FALSE)
    } else {
      cat(sprintf("⚠️ Token test returned status %s\n", status))
      return(FALSE)
    }
  }, error = function(e) {
    cat(sprintf("❌ Error testing token: %s\n", e$message))
    return(FALSE)
  })
}

# Note: CAS connection testing is now handled by the working method in R/cas_connection.R
# This file contains token validation functions used during authentication
