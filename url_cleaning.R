library(tidyverse)
library(readxl)

source("function_library.R")

df <- read_excel("STP_Facebook_Scrape_MachineLearning_TrainingPosts.xlsx") |> janitor::clean_names()

vars_int <- c("original_number_for_this_post", "random_number_for_this_post", "message_and_link", "original_prong_1_purpose", "coding_explanation_purpose", "original_prong_2_discipline", "coding_explanation_discipline", "original_prong_3_identity_of_poster", "coding_explanation_poster")

df <- df |> 
  select(all_of(vars_int)) |> 
  rename(orig_num = original_number_for_this_post,
         rand_num = random_number_for_this_post,
         full_post = message_and_link,
         purpose = original_prong_1_purpose,
         purpose_exp = coding_explanation_purpose,
         disc = original_prong_2_discipline,
         disc_exp = coding_explanation_discipline,
         identity = original_prong_3_identity_of_poster,
         identity_exp = coding_explanation_poster)


# Extracting domain/article and url info
df <- df %>%
  mutate(post_no_url = str_replace_all(full_post, "http[s]*:\\S+", "URL"))

# Create a column containing all urls from post
df <- df %>%
  mutate(url = str_extract_all(full_post, "http[s]*:\\S+"))


sum(is.null(df$url))
# Posts that had no urls output this in the url column, so setting that to NA to make later transformations easier
df[df == "character(0)"] <- NA




# Creating a seperate column for each url since we had posts with multiple urls
df <- df %>%
  mutate(url = map(url, ~set_names(., paste0("", seq_along(.))))) %>%
  unnest_wider(url, names_sep = "_")

# Since we are going to apply a function across the url columns, we need to save the names to an object to act on
url_columns <- grep("^url_", names(df), value = TRUE)

# This function creates a domain information column for each url
df <- create_domain_columns(df, url_columns)

# This function creates a article title information column for each url
df <- create_title_columns(df, url_columns)

# This function creates a columns for all relevant information in each url
df <- create_info_columns(df, url_columns)

# Collapsing information down to a single string
domain_cols <- grep("^domain_", names(df), value = TRUE)

title_cols <- grep("^title_", names(df), value = TRUE)

info_cols <- grep("^info_", names(df), value = TRUE)

df <- unite(df, domains, all_of(domain_cols), sep = " ") %>%
  unite(titles, all_of(title_cols), sep = " ") %>%
  unite(infos, all_of(info_cols), sep = " ")

# Saving post with url info to new column and domain/article
df <- df %>%
  mutate(post_comb = str_remove_all(full_post, "http[s]*:\\S+"))

df$post_info <- paste(df$post_comb, df$infos, sep = " ")

df$post_comb <- paste(df$post_comb, df$domains, sep = " ")
df$post_comb <- paste(df$post_comb, df$titles, sep = " ")


write.csv(df, "data/url_cleaning.csv")
