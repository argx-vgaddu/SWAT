# Main Authentication Function
# 
# Primary function for SAS Viya OAuth authentication

#' @title Authenticate with SAS Viya
#' @description Main function to authenticate with SAS Viya and obtain CAS tokens
#' @return SASViyaOAuth client object
#' @import httr
#' @import jsonlite
#' @import lubridate
#' @import R6
#' @export
authenticate_sas <- function() {
  cat("🚀 SAS Viya OAuth 2.0 - CAS Token Management\n")
  cat(paste(rep("=", 55), collapse = ""), "\n")
  
  # Source required files if not already loaded
  if (!exists("validate_env_file")) {
    source("R/config.R")
  }
  if (!exists("SASViyaOAuth")) {
    source("R/SASViyaOAuth.R")
  }
  if (!exists("test_token_with_cas_rest")) {
    source("R/testing.R")
  }
  
  # Validate environment configuration
  if (!validate_env_file()) {
    cat("\n📋 Setup Instructions:\n")
    cat("1. Copy env.template to .env\n")
    cat("2. Edit .env with your actual SAS Viya credentials\n")
    cat("3. Run the script again\n")
    return(NULL)
  }
  
  sas_config <- get_config()
  
  # Create OAuth client
  oauth_client <- SASViyaOAuth$new(
    base_url = sas_config$base_url,
    client_id = sas_config$client_id,
    username = sas_config$username,
    password = sas_config$password
  )
  
  # Try to load existing tokens first
  if (oauth_client$load_tokens()) {
    cat("🔍 Checking if existing tokens are valid...\n")
    access_token <- oauth_client$get_valid_access_token()
    
    if (!is.null(access_token)) {
      cat("✅ Using existing valid tokens (auto-refreshed if needed)!\n")
      cat(sprintf("🔑 Access Token: %s...\n", substr(access_token, 1, 50)))
    } else {
      cat("⚠️ Existing tokens are expired and couldn't be refreshed. Getting new tokens...\n")
      tokens <- oauth_client$authenticate()
      access_token <- tokens$access_token
    }
  } else {
    # No existing tokens, start fresh authentication
    cat("🔐 No existing tokens found. Starting fresh authentication...\n")
    tokens <- oauth_client$authenticate()
    access_token <- tokens$access_token
  }
  
  # Test the token with CAS REST API
  cas_test_success <- test_token_with_cas_rest(access_token, sas_config$base_url)
  
  # Fallback to general REST API test
  if (!cas_test_success) {
    test_standard_rest_api(access_token, sas_config$base_url)
  }
  
  cat("\n📋 Token Summary:\n")
  cat(sprintf("Access Token: %s...\n", substr(access_token, 1, 50)))
  if (!is.null(oauth_client$tokens$expires_at)) {
    cat(sprintf("Expires At: %s\n", oauth_client$tokens$expires_at))
  }
  if (!is.null(oauth_client$tokens$refresh_token)) {
    cat("Refresh Token Available: Yes\n")
  }
  
  cat("\n✅ SUCCESS! Your CAS tokens are ready to use.\n")
  cat("💡 Tokens saved to: cas_tokens.json\n")
  cat("💡 Next time you run this, it will auto-refresh if needed!\n")
  
  return(oauth_client)
}
