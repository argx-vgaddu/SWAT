# SASViyaOAuth R6 Class
# 
# This class handles OAuth 2.0 authentication flow with SAS Viya,
# including authorization code retrieval, token exchange, and token refresh.

#' @title SAS Viya OAuth 2.0 Client
#' @description R6 class for handling OAuth 2.0 authentication with SAS Viya
#' @import R6
#' @import httr
#' @import jsonlite
#' @import lubridate
#' @export
SASViyaOAuth <- R6::R6Class("SASViyaOAuth",
  public = list(
    #' @field base_url Base URL of the SAS Viya server
    base_url = NULL,
    
    #' @field client_id OAuth client ID
    client_id = NULL,
    
    #' @field username Username for authentication
    username = NULL,
    
    #' @field password Password for authentication
    password = NULL,
    
    #' @field tokens Current OAuth tokens
    tokens = list(),
    
    #' @field auth_url Authorization endpoint URL
    auth_url = NULL,
    
    #' @field token_url Token endpoint URL
    token_url = NULL,
    
    #' @description Initialize the OAuth client
    #' @param base_url Base URL of the SAS Viya server
    #' @param client_id OAuth client ID
    #' @param username Username for authentication
    #' @param password Password for authentication
    initialize = function(base_url, client_id, username, password) {
      self$base_url <- sub("/$", "", base_url)  # Remove trailing slash
      self$client_id <- client_id
      self$username <- username
      self$password <- password
      
      # OAuth endpoints
      self$auth_url <- paste0(self$base_url, "/SASLogon/oauth/authorize")
      self$token_url <- paste0(self$base_url, "/SASLogon/oauth/token")
    },
    
    #' @description Get authorization code via browser (manual URL capture)
    #' @return Authorization code string
    get_authorization_code = function() {
      cat("🔐 Starting OAuth authorization flow...\n")
      
      # Build authorization URL (without redirect_uri since it's not registered)
      auth_params <- list(
        response_type = "code",
        client_id = self$client_id,
        scope = "openid"  # Add scope if needed
      )
      
      # Create the authorization URL
      auth_url <- modify_url(self$auth_url, query = auth_params)
      
      cat(sprintf("📋 Authorization URL: %s\n", auth_url))
      cat("🌐 Opening browser for authorization...\n")
      
      # Open browser
      browseURL(auth_url)
      
      cat("\n", paste(rep("=", 60), collapse = ""), "\n")
      cat("📌 MANUAL STEP REQUIRED:\n")
      cat("1. Complete the login process in your browser\n")
      cat("2. After login, you'll be redirected to an error page\n")
      cat("3. Look at the URL in your browser - it will contain 'code=...'\n")
      cat("4. Copy the authorization code from the URL\n")
      cat(paste(rep("=", 60), collapse = ""), "\n\n")
      
      # Prompt user to enter the authorization code manually
      repeat {
        cat("🔑 Please paste the authorization code from the URL: ")
        flush.console()  # Ensure the prompt is displayed
        
        auth_code <- trimws(scan(what = character(), nmax = 1, quiet = TRUE))
        
        if (length(auth_code) == 0 || nchar(auth_code) == 0) {
          cat("❌ Please enter a valid authorization code\n")
          next
        }
        
        # Basic validation - authorization codes are typically long alphanumeric strings
        if (nchar(auth_code) < 10) {
          cat("❌ Authorization code seems too short. Please check and try again.\n")
          next
        }
        
        cat(sprintf("✅ Authorization code received: %s...\n", substr(auth_code, 1, 20)))
        return(auth_code)
      }
    },
    
    #' @description Exchange authorization code for tokens
    #' @param authorization_code The authorization code to exchange
    #' @return List of tokens
    exchange_code_for_tokens = function(authorization_code) {
      cat("🔄 Exchanging authorization code for tokens...\n")
      
      # Prepare token request (without redirect_uri since it's not registered)
      token_data <- list(
        grant_type = "authorization_code",
        code = authorization_code,
        client_id = self$client_id
      )
      
      tryCatch({
        response <- POST(
          url = self$token_url,
          body = token_data,
          encode = "form",
          authenticate(self$username, self$password),
          add_headers(Accept = "application/json"),
          timeout(30)
        )
        
        cat(sprintf("📡 Token request status: %s\n", status_code(response)))
        
        if (status_code(response) == 200) {
          self$tokens <- content(response, "parsed", encoding = "UTF-8")
          
          # Add expiration times
          now <- Sys.time()
          if (!is.null(self$tokens$expires_in)) {
            self$tokens$expires_at <- format(now + seconds(self$tokens$expires_in), "%Y-%m-%dT%H:%M:%S")
          }
          if (!is.null(self$tokens$refresh_expires_in)) {
            self$tokens$refresh_expires_at <- format(now + seconds(self$tokens$refresh_expires_in), "%Y-%m-%dT%H:%M:%S")
          }
          
          cat("✅ Tokens received successfully!\n")
          return(self$tokens)
        } else {
          cat(sprintf("❌ Token request failed: %s\n", status_code(response)))
          cat(sprintf("Response: %s\n", content(response, "text", encoding = "UTF-8")))
          stop_for_status(response)
        }
      }, error = function(e) {
        cat(sprintf("❌ Error during token exchange: %s\n", e$message))
        stop(e)
      })
    },
    
    #' @description Refresh the access token using refresh token
    #' @return Updated tokens
    refresh_access_token = function() {
      if (length(self$tokens) == 0 || is.null(self$tokens$refresh_token)) {
        stop("No refresh token available")
      }
      
      cat("🔄 Refreshing access token...\n")
      
      refresh_data <- list(
        grant_type = "refresh_token",
        refresh_token = self$tokens$refresh_token,
        client_id = self$client_id
      )
      
      tryCatch({
        response <- POST(
          url = self$token_url,
          body = refresh_data,
          encode = "form",
          authenticate(self$username, self$password),
          add_headers(Accept = "application/json"),
          timeout(30)
        )
        
        if (status_code(response) == 200) {
          new_tokens <- content(response, "parsed", encoding = "UTF-8")
          
          # Update tokens
          self$tokens <- modifyList(self$tokens, new_tokens)
          
          # Update expiration times
          now <- Sys.time()
          if (!is.null(new_tokens$expires_in)) {
            self$tokens$expires_at <- format(now + seconds(new_tokens$expires_in), "%Y-%m-%dT%H:%M:%S")
          }
          
          # Save the refreshed tokens to file
          self$save_tokens()
          
          cat("✅ Access token refreshed successfully!\n")
          return(self$tokens)
        } else {
          cat(sprintf("❌ Token refresh failed: %s\n", status_code(response)))
          cat(sprintf("Response: %s\n", content(response, "text", encoding = "UTF-8")))
          stop_for_status(response)
        }
      }, error = function(e) {
        cat(sprintf("❌ Error during token refresh: %s\n", e$message))
        stop(e)
      })
    },
    
    #' @description Get a valid access token, refreshing if necessary
    #' @return Access token string or NULL
    get_valid_access_token = function() {
      if (length(self$tokens) == 0) {
        return(NULL)
      }
      
      # Check if token is expired
      if (!is.null(self$tokens$expires_at)) {
        expires_at <- as.POSIXct(self$tokens$expires_at, format = "%Y-%m-%dT%H:%M:%S")
        if (Sys.time() >= expires_at - minutes(5)) {  # Refresh 5 minutes before expiry
          tryCatch({
            self$refresh_access_token()
          }, error = function(e) {
            cat(sprintf("⚠️ Failed to refresh token: %s\n", e$message))
            return(NULL)
          })
        }
      }
      
      return(self$tokens$access_token)
    },
    
    #' @description Save tokens to file
    #' @param filename Path to save tokens file
    save_tokens = function(filename = "cas_tokens.json") {
      if (length(self$tokens) > 0) {
        write_json(self$tokens, filename, pretty = TRUE, auto_unbox = TRUE)
        cat(sprintf("💾 Tokens saved to %s\n", filename))
      }
    },
    
    #' @description Load tokens from file
    #' @param filename Path to tokens file
    #' @return TRUE if tokens loaded successfully, FALSE otherwise
    load_tokens = function(filename = "cas_tokens.json") {
      # Check if file exists first to avoid warning
      if (!file.exists(filename)) {
        cat(sprintf("📂 No saved tokens found at %s\n", filename))
        return(FALSE)
      }
      
      tryCatch({
        self$tokens <- read_json(filename)
        cat(sprintf("📂 Tokens loaded from %s\n", filename))
        return(TRUE)
      }, error = function(e) {
        cat(sprintf("❌ Error loading tokens: %s\n", e$message))
        return(FALSE)
      })
    },
    
    #' @description Complete OAuth flow: get authorization code and exchange for tokens
    #' @param save_tokens Whether to save tokens to file
    #' @return Tokens list
    authenticate = function(save_tokens = TRUE) {
      tryCatch({
        # Step 1: Get authorization code
        auth_code <- self$get_authorization_code()
        
        # Step 2: Exchange for tokens
        tokens <- self$exchange_code_for_tokens(auth_code)
        
        # Save tokens if requested
        if (save_tokens) {
          self$save_tokens()
        }
        
        return(tokens)
      }, error = function(e) {
        cat(sprintf("❌ Authentication failed: %s\n", e$message))
        stop(e)
      })
    }
  )
)
