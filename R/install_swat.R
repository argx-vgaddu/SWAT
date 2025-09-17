# SWAT Installation Helper for Windows
# 
# This script helps install the correct version of SWAT for Windows
# Based on: https://github.com/sassoftware/R-swat/releases

#' @title Install SWAT for Windows (Recommended Method)
#' @description Install SWAT package from GitHub using remotes
#' @param method Installation method: "remotes" (default) or "binary"
#' @param version Version to install when using binary method (default: "1.7.0")
#' @param force Force reinstallation even if already installed
#' @return TRUE if successful, FALSE otherwise
install_swat_windows <- function(method = "remotes", version = "1.7.0", force = FALSE) {
  
  cat("\n")
  cat("🔧 SWAT Installation Helper for Windows\n")
  cat(paste(rep("=", 50), collapse = ""), "\n\n")
  
  # Check if already installed
  if (!force && requireNamespace("swat", quietly = TRUE)) {
    current_version <- packageVersion("swat")
    cat(sprintf("✅ SWAT is already installed (version %s)\n", current_version))
    cat("   Use install_swat_windows(force = TRUE) to reinstall\n")
    return(TRUE)
  }
  
  # Method 1: Install using remotes (recommended)
  if (method == "remotes") {
    cat("📥 Installing SWAT from GitHub using remotes (recommended method)...\n")
    cat("   This method automatically handles dependencies and builds\n\n")
    
    tryCatch({
      # Install remotes if not available
      if (!requireNamespace("remotes", quietly = TRUE)) {
        cat("Installing remotes package first...\n")
        install.packages("remotes")
      }
      
      # Install SWAT from GitHub
      cat("Installing SWAT from GitHub repository...\n")
      remotes::install_github("sassoftware/R-swat")
      
      # Verify installation
      if (requireNamespace("swat", quietly = TRUE)) {
        library(swat)
        installed_version <- packageVersion("swat")
        cat("\n✅ SWAT installed successfully!\n")
        cat(sprintf("   Version: %s\n", installed_version))
        cat("   Method: GitHub repository (remotes)\n")
        cat("   Type: Source compilation\n")
        return(TRUE)
      } else {
        cat("❌ SWAT installation failed - package not loadable\n")
        return(FALSE)
      }
      
    }, error = function(e) {
      cat(sprintf("⚠️ remotes installation failed: %s\n", e$message))
      cat("Falling back to binary installation method...\n\n")
      # Fall back to binary method
      return(install_swat_binary(version))
    })
    
  } else if (method == "binary") {
    return(install_swat_binary(version))
  } else {
    cat(sprintf("❌ Unknown installation method: %s\n", method))
    cat("   Available methods: 'remotes', 'binary'\n")
    return(FALSE)
  }
}

#' @title Install SWAT using Binary Method
#' @description Install SWAT from pre-compiled binary
#' @param version Version to install
#' @return TRUE if successful, FALSE otherwise
install_swat_binary <- function(version = "1.7.0") {
  
  # Define available versions
  available_versions <- list(
    "1.7.0" = "https://github.com/sassoftware/R-swat/releases/download/v1.7.0/r-swat-1.7.0-win64-REST-only.tar.gz",
    "1.6.2" = "https://github.com/sassoftware/R-swat/releases/download/v1.6.2/r-swat-1.6.2-win64-REST-only.tar.gz",
    "1.6.1" = "https://github.com/sassoftware/R-swat/releases/download/v1.6.1/r-swat-1.6.1-win64-REST-only.tar.gz",
    "1.6.0" = "https://github.com/sassoftware/R-swat/releases/download/v1.6.0/r-swat-1.6.0-win64-REST-only.tar.gz",
    "1.5.0" = "https://github.com/sassoftware/R-swat/releases/download/v1.5.0/r-swat-1.5.0-win64-REST-only.tar.gz",
    "1.4.0" = "https://github.com/sassoftware/R-swat/releases/download/v1.4.0/r-swat-1.4.0-win64-REST-only.tar.gz",
    "1.3.0" = "https://github.com/sassoftware/R-swat/releases/download/v1.3.0/r-swat-1.3.0-win64-REST-only.tar.gz",
    "1.2.1" = "https://github.com/sassoftware/R-swat/releases/download/v1.2.1/r-swat-1.2.1-win64-REST-only.tar.gz",
    "1.1.0" = "https://github.com/sassoftware/R-swat/releases/download/1.1.0/r-swat-1.1.0-win64-REST-only.tar.gz"
  )
  
  # Check if requested version is available
  if (!version %in% names(available_versions)) {
    cat(sprintf("❌ Version %s not found in available versions\n", version))
    cat("📋 Available versions:\n")
    for (v in names(available_versions)) {
      cat(sprintf("   - %s\n", v))
    }
    return(FALSE)
  }
  
  # Get the download URL
  download_url <- available_versions[[version]]
  
  cat(sprintf("📥 Installing SWAT version %s for Windows\n", version))
  cat("   This is the REST-only version suitable for OAuth authentication\n")
  cat(sprintf("   Source: %s\n\n", download_url))
  
  # Try to install
  tryCatch({
    install.packages(
      download_url,
      repos = NULL,
      type = 'file',
      quiet = FALSE
    )
    
    # Verify installation
    if (requireNamespace("swat", quietly = TRUE)) {
      library(swat)
      installed_version <- packageVersion("swat")
      cat("\n✅ SWAT installed successfully!\n")
      cat(sprintf("   Version: %s\n", installed_version))
      cat("   Type: Windows 64-bit REST-only\n")
      cat("\n📚 Next steps:\n")
      cat("   1. Ensure you have a valid CAS token (run authenticate_sas())\n")
      cat("   2. Load SWAT: library(swat)\n")
      cat("   3. Connect to CAS: source('main.R'); conn <- connect_to_cas()\n")
      return(TRUE)
    } else {
      cat("⚠️ Installation completed but package not found\n")
      return(FALSE)
    }
    
  }, error = function(e) {
    cat(sprintf("❌ Installation failed: %s\n", e$message))
    cat("\n💡 Troubleshooting:\n")
    cat("   1. Check your internet connection\n")
    cat("   2. Verify R version >= 3.4.0\n")
    cat("   3. Try a different version: install_swat_windows(version = '1.6.2')\n")
    cat("   4. Download manually from: https://github.com/sassoftware/R-swat/releases\n")
    return(FALSE)
  })
}

#' @title Check System Requirements
#' @description Verify system meets SWAT requirements
check_swat_requirements <- function() {
  cat("\n🔍 Checking System Requirements for SWAT\n")
  cat(paste(rep("-", 40), collapse = ""), "\n\n")
  
  requirements_met <- TRUE
  
  # Check R version
  r_version <- getRversion()
  min_version <- "3.4.0"
  
  if (r_version >= min_version) {
    cat(sprintf("✅ R version: %s (>= %s required)\n", r_version, min_version))
  } else {
    cat(sprintf("❌ R version: %s (>= %s required)\n", r_version, min_version))
    requirements_met <- FALSE
  }
  
  # Check OS
  os_info <- Sys.info()
  if (os_info["sysname"] == "Windows") {
    cat(sprintf("✅ Operating System: Windows %s\n", os_info["release"]))
  } else {
    cat(sprintf("⚠️ Operating System: %s\n", os_info["sysname"]))
    cat("   This installer is for Windows. Visit GitHub for other OS versions.\n")
    requirements_met <- FALSE
  }
  
  # Check architecture
  arch <- Sys.info()["machine"]
  if (grepl("64", arch) || .Machine$sizeof.pointer == 8) {
    cat("✅ Architecture: 64-bit\n")
  } else {
    cat("❌ Architecture: 32-bit (64-bit required)\n")
    requirements_met <- FALSE
  }
  
  # Check for CAS token
  if (file.exists("cas_tokens.json")) {
    tokens <- jsonlite::read_json("cas_tokens.json")
    if (!is.null(tokens$expires_at)) {
      expires <- as.POSIXct(tokens$expires_at)
      if (expires > Sys.time()) {
        time_left <- difftime(expires, Sys.time(), units = "hours")
        cat(sprintf("✅ CAS token found (valid for %.1f hours)\n", as.numeric(time_left)))
      } else {
        cat("⚠️ CAS token found but expired\n")
        cat("   Run: source('R/authenticate.R'); authenticate_sas()\n")
      }
    }
  } else {
    cat("⚠️ No CAS token found\n")
    cat("   Run: source('R/authenticate.R'); authenticate_sas()\n")
  }
  
  cat("\n")
  if (requirements_met) {
    cat("✅ All requirements met! Ready to install SWAT.\n")
  } else {
    cat("⚠️ Some requirements not met. Installation may fail.\n")
  }
  
  return(requirements_met)
}

#' @title List Available SWAT Versions
#' @description Show all available SWAT versions for Windows
list_swat_versions <- function() {
  cat("\n📋 Available SWAT Versions for Windows\n")
  cat(paste(rep("-", 40), collapse = ""), "\n\n")
  
  versions <- c(
    "1.7.0" = "Latest stable release",
    "1.6.2" = "Previous stable release", 
    "1.6.1" = "Bug fixes",
    "1.6.0" = "Feature release",
    "1.5.0" = "Older stable",
    "1.4.0" = "Legacy version",
    "1.3.0" = "Legacy version",
    "1.2.1" = "Legacy version",
    "1.1.0" = "Legacy version (as referenced in SAS Viya R Perspective)"
  )
  
  for (v in names(versions)) {
    cat(sprintf("  %s - %s\n", v, versions[v]))
  }
  
  cat("\n💡 To install a specific version:\n")
  cat("   install_swat_windows(version = '1.7.0')\n")
  cat("\n📖 For more details, visit:\n")
  cat("   https://github.com/sassoftware/R-swat/releases\n")
  cat("   https://github.com/qi-yue/sas-viya-the-R-perspective\n")
}

#' @title Ensure SWAT is Installed
#' @description Quietly check if SWAT is installed, install if not
#' @param quiet If TRUE, suppress installation messages (default: TRUE)
#' @return TRUE if SWAT is available, FALSE if installation failed
ensure_swat_installed <- function(quiet = TRUE) {
  # Check if SWAT is already available
  if (requireNamespace("swat", quietly = TRUE)) {
    # Load SWAT library
    library(swat, quietly = quiet)
    return(TRUE)
  }
  
  # SWAT not found, attempt installation
  if (!quiet) {
    cat("📦 SWAT not found. Installing automatically...\n")
  }
  
  # Try to install SWAT using the remotes method (quieter)
  success <- tryCatch({
    # Install remotes if not available
    if (!requireNamespace("remotes", quietly = TRUE)) {
      if (!quiet) cat("Installing remotes package...\n")
      install.packages("remotes", quiet = quiet)
    }
    
    # Install SWAT from GitHub
    if (!quiet) cat("Installing SWAT from GitHub...\n")
    remotes::install_github("sassoftware/R-swat", quiet = quiet)
    
    # Verify installation
    if (requireNamespace("swat", quietly = TRUE)) {
      library(swat, quietly = quiet)
      if (!quiet) {
        cat("✅ SWAT installed successfully!\n")
        cat(sprintf("   Version: %s\n", packageVersion("swat")))
      }
      return(TRUE)
    } else {
      return(FALSE)
    }
    
  }, error = function(e) {
    if (!quiet) {
      cat("⚠️ Automatic SWAT installation failed.\n")
      cat("💡 To install manually, run: install_swat_windows()\n")
      cat(sprintf("   Error: %s\n", e$message))
    }
    return(FALSE)
  })
  
  return(success)
}

# Print usage instructions (only when sourced interactively)
if (interactive()) {
  cat("\n")
  cat("📦 SWAT Installation Helper Loaded\n")
  cat(paste(rep("=", 50), collapse = ""), "\n")
  cat("\nAvailable functions:\n")
  cat("  • ensure_swat_installed()   - Auto-install SWAT if needed (used by main.R)\n")
  cat("  • check_swat_requirements() - Check system requirements\n")
  cat("  • list_swat_versions()      - Show available versions\n")
  cat("  • install_swat_windows()    - Install SWAT (default: v1.7.0)\n")
  cat("\n🚀 Quick install:\n")
  cat("  > install_swat_windows()\n")
  cat("\n💡 Or install specific version:\n")
  cat("  > install_swat_windows(version = '1.1.0')\n")
  cat("\n")
}
