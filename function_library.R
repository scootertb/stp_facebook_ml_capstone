extract_domain <- function(url){
  if (is.na(url) || url == "") {
    return("")
  }
  domain <- str_extract(url, "http[s]*://([[a-zA-Z0-9]\\.]*)", group = 1)
  return(domain)
}

create_domain_columns <- function(df, url_columns) {
  # Iterate over each URL column to create domain columns
  for (url_col in url_columns) {
    domain_col <- paste0("domain_", url_col)
    df <- df %>%
      mutate(!!domain_col := map_chr(get(url_col), extract_domain))
  }
  return(df)
}


extract_title <- function(url) {
  tryCatch({
    if (is.na(url) || url == "") {
      return("")
    }
    title = str_extract_all(url, "(-*[a-zA-Z]*-+[a-zA-Z]*)")
    title = map(title, ~ paste(unlist(.), collapse = ""))
    title = as.character(title)
    title = str_replace_all(title, "-", " ")
    
    if (title == "") {
      return("")
    }
    
    return(title)
  }, error = function(e) {
    return("")
  })
}

create_title_columns <- function(df, url_columns) {
  # Iterate over each URL column to create domain columns
  for (url_col in url_columns) {
    title_col <- paste0("title_", url_col)
    df <- df %>%
      mutate(!!title_col := map_chr(get(url_col), extract_title))
  }
  return(df)
}