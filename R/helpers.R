# Helper Functions
# 
# Utility functions for token management and status checking

#' @title Check Token Status
#' @description Display current token status information
#' @import jsonlite
#' @export
check_token_status <- function() {
  cat("\n📊 CAS Token Status Check:\n")
  cat(paste(rep("-", 50), collapse = ""), "\n")
  
  # Check if token file exists
  if (file.exists("cas_tokens.json")) {
    cat("✅ Token file exists: cas_tokens.json\n")
    
    # Load and display token info
    tryCatch({
      tokens <- read_json("cas_tokens.json")
      cat(sprintf("   - Access Token: %s...\n", substr(tokens$access_token, 1, 30)))
      
      if (!is.null(tokens$expires_at)) {
        expires_at <- as.POSIXct(tokens$expires_at, format = "%Y-%m-%dT%H:%M:%S")
        time_left <- difftime(expires_at, Sys.time(), units = "mins")
        
        if (time_left > 0) {
          cat(sprintf("   - Expires in: %.1f minutes\n", as.numeric(time_left)))
        } else {
          cat("   - Token is EXPIRED\n")
        }
      }
      
      if (!is.null(tokens$refresh_token)) {
        cat("   - Refresh Token: Available\n")
      }
    }, error = function(e) {
      cat(sprintf("❌ Error reading token file: %s\n", e$message))
    })
  } else {
    cat("❌ No token file found (cas_tokens.json)\n")
    cat("   Run authenticate_sas() to authenticate and generate tokens\n")
  }
  
  cat(paste(rep("-", 50), collapse = ""), "\n")
}

#' @title Get Current Token
#' @description Quick retrieval of current access token
#' @return Access token string or NULL
#' @import jsonlite
#' @export
get_current_token <- function() {
  if (file.exists("cas_tokens.json")) {
    tokens <- read_json("cas_tokens.json")
    return(tokens$access_token)
  } else {
    cat("❌ No token file found. Run authenticate_sas() first to authenticate.\n")
    return(NULL)
  }
}

#' @title Get CAS Tokens with Auto-refresh
#' @description Get CAS tokens, automatically refreshing if needed
#' @return Tokens list
#' @export
get_cas_tokens <- function() {
  # Source required files if not already loaded
  if (!exists("get_config")) {
    source("R/config.R")
  }
  if (!exists("SASViyaOAuth")) {
    source("R/SASViyaOAuth.R")
  }
  
  sas_config <- get_config()
  
  oauth_client <- SASViyaOAuth$new(
    base_url = sas_config$base_url,
    client_id = sas_config$client_id,
    username = sas_config$username,
    password = sas_config$password
  )
  
  # Try to load and refresh existing tokens first
  if (oauth_client$load_tokens()) {
    access_token <- oauth_client$get_valid_access_token()
    if (!is.null(access_token)) {
      cat("✅ Using existing valid token (auto-refreshed if needed)\n")
      return(oauth_client$tokens)
    }
  }
  
  # If no valid tokens, start fresh authentication
  cat("🔐 Starting new authentication flow...\n")
  return(oauth_client$authenticate())
}

#' @title Get Current Valid Access Token
#' @description Get a valid access token, refreshing if necessary
#' @return Access token string or NULL if failed
#' @export
get_current_token <- function() {
  # Source required files if not already loaded
  if (!exists("get_config")) {
    source("R/config.R")
  }
  if (!exists("SASViyaOAuth")) {
    source("R/SASViyaOAuth.R")
  }
  
  # Check if tokens file exists
  if (!file.exists("cas_tokens.json")) {
    cat("❌ No OAuth token found. Please run authenticate_sas() first.\n")
    return(NULL)
  }
  
  sas_config <- get_config()
  
  oauth_client <- SASViyaOAuth$new(
    base_url = sas_config$base_url,
    client_id = sas_config$client_id,
    username = sas_config$username,
    password = sas_config$password
  )
  
  # Load existing tokens and get valid access token (auto-refreshes if needed)
  if (!oauth_client$load_tokens()) {
    cat("❌ Failed to load OAuth tokens. Please run authenticate_sas() first.\n")
    return(NULL)
  }
  
  access_token <- oauth_client$get_valid_access_token()
  if (is.null(access_token)) {
    cat("❌ Failed to get valid OAuth token. Please run authenticate_sas() to refresh.\n")
    return(NULL)
  }
  
  return(access_token)
}