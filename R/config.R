# Configuration Functions
# 
# Functions for managing SAS Viya configuration from environment variables

#' @title Get SAS Viya Configuration
#' @description Read configuration from .env file and environment variables
#' @return List with base_url, client_id, username, and password
#' @export
get_config <- function() {
  # Read .env file
  if (file.exists(".env")) {
    env_vars <- readLines(".env")
    for (line in env_vars) {
      # Skip comments and empty lines
      if (!grepl("^#", line) && nchar(trimws(line)) > 0) {
        # Parse KEY=VALUE
        parts <- strsplit(line, "=", fixed = TRUE)[[1]]
        if (length(parts) == 2) {
          key <- trimws(parts[1])
          value <- trimws(parts[2])
          # Remove quotes if present
          value <- gsub("^['\"]|['\"]$", "", value)
          Sys.setenv(key = value)
          # Set the actual environment variable
          do.call(Sys.setenv, setNames(list(value), key))
        }
      }
    }
  }
  
  # Get configuration from environment variables
  config <- list(
    base_url = Sys.getenv("SAS_BASE_URL"),
    client_id = Sys.getenv("SAS_CLIENT_ID"),
    username = Sys.getenv("SAS_USERNAME"),
    password = Sys.getenv("SAS_PASSWORD"),
    scope = Sys.getenv("SAS_SCOPE", "openid"),
    token_file = Sys.getenv("SAS_TOKEN_FILE", "cas_tokens.json"),
    test_endpoint = Sys.getenv("SAS_TEST_ENDPOINT", "/compute/contexts"),
    # CAS-specific configurations - read from .env file
    cas_host = Sys.getenv("cas_host", ""),
    cas_port = as.integer(Sys.getenv("cas_port", "443")),
    cas_protocol = Sys.getenv("cas_protocol", "https"),
    cas_path = Sys.getenv("cas_path", "/cas-shared-default-http")
  )
  
  # Auto-detect CAS host from base_url if not explicitly set
  if (config$cas_host == "" && config$base_url != "") {
    cas_host <- gsub("https?://", "", config$base_url)
    cas_host <- strsplit(cas_host, "/")[[1]][1]
    cas_host <- strsplit(cas_host, ":")[[1]][1]
    config$cas_host <- cas_host
  }
  
  return(config)
}

#' @title Validate Environment Configuration
#' @description Check if .env file exists and contains required variables
#' @return TRUE if configuration is valid, FALSE otherwise
#' @export
validate_env_file <- function() {
  if (!file.exists(".env")) {
    cat("❌ Environment file '.env' not found!\n")
    
    # Check if template exists
    if (file.exists("env.template")) {
      cat("📋 Template file 'env.template' exists.\n")
    } else {
      cat("📝 Creating env.template file...\n")
      template_content <- c(
        "# SAS Viya Configuration",
        "SAS_BASE_URL=https://your-sas-viya-server.com",
        "SAS_CLIENT_ID=your-client-id",
        "SAS_USERNAME=your-username",
        "SAS_PASSWORD=your-password"
      )
      writeLines(template_content, "env.template")
      cat("✅ Template created: env.template\n")
    }
    return(FALSE)
  }
  
  sas_config <- get_config()
  
  # Check for required variables
  required_vars <- c("base_url", "client_id", "username", "password")
  missing_vars <- character()
  
  for (var in required_vars) {
    if (is.null(sas_config[[var]]) || nchar(sas_config[[var]]) == 0) {
      missing_vars <- c(missing_vars, toupper(paste0("SAS_", var)))
    }
  }
  
  if (length(missing_vars) > 0) {
    cat("❌ Missing required environment variables:\n")
    for (var in missing_vars) {
      cat(sprintf("   - %s\n", var))
    }
    return(FALSE)
  }
  
  cat("✅ Environment configuration validated successfully!\n")
  return(TRUE)
}
