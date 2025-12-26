# DSHB Capstone - Classifying STP Facebook Posts
## Project Background
For this project, we are working alongside the Gernsbacher Lab in order to build machine learning models that will classify Facebook posts from the Society of Teaching Psychology (STP) Page. The lab is employing undergraduate RAs to manually code each post but there are over 15000 posts that have been scraped as of the start of this ML project. The goal in creating these models is to more efficiently label these posts. In order to answer different questions, there are three different prongs of labeling to be done on the dataset:

Prong 1: Purpose
- Request
  - Reqeusts materials
  - Requests research
  - Requests collaboration
  - Requests advice
  - Requests commiseration
  - Uncodable request (Not included in Models)
- Share
  - Shares STP-specific information
  - Shares professional information
  - Shares materials
  - Shares event information
  - Shares research
  - Shares advice
  - Shares personal information
  - Uncodable Share
- Uncodable Purpose

 Prong 2: Discipline
 - Yes - Syllabus
 - Yes - Textbook
 - Yes - Job posting
 - No

Prong 3: Identity
- Graduate Student
- K-12 Teacher
- Non K-12 Professor
- Unspecified Teacher
- Non-Instructor poster
- Uncodable Poster

## Codebook
training dataset
- Original Number for this Post - Original number of post from when it was scraped
- Random Number for this Post - Randomized number for the post
- Message and Link - Contains the full text of the post which includes any urls contained in the post
- ORIGINAL Prong 1: Purpose - The label assigned to this post by coder
- Coding Explanation: Purpose - Coder's explanation for label coding
- ORIGINAL Prong 2: Discipline - The label assigned to this post by coder
- Coding Explanation: Discipline - Coder's explanation for label coding
- ORIGINAL Prong 3: Identity of Poster - The label assigned to this post by coder
- Coding Explanation: Poster - Coder's explanation for label coding


url_cleaning.csv
- full_post : contains the full contents of the facebook post
- purpose : manually coded purpose of the post ("Shares advice", "Shares event information", "Shares materials", "Shares personal information", "Shares professional information", "Shares research", "Shares STP-specific information", "Requests materials", "Requests advice", "Requests collaboration", "Requests research", "Requests commiseration")
- purpose_exp : Explanation of purpose coding
- disc : manually coded discipline of the post
- disc_exp : explanation of discipline coding
- identity : manually coded identity of the poster from post
- identity_exp : explanation of identity coding
- post_no_url : text of full post with urls removed
- domains : url domain from url(s) in post
- titles : article title(s) pulled from url(s)
- infos : relevant information pulled from url(s)
- post_comb : full post with urls replaced with url domains and article titles
- post_info : full post with urls replaced with relevant information
## Workflow

### Level 1 Models - Simple Classifiers
These are simpler models that uses simpler algorithms (glmnet/lasso, random forest, etc.) to create class predictions based on our training data. The reason we are referring to these as simple classifiers is because they are simply taking a bag of words approach that calculates a tf-idf (term frequency / inverse document frequency) metric. So essentially these models are making a predictions solely based on what word (or n-gram) frequencies are most common in a class and using that for predictions. 

### Level 2 Models - Structured Topics Modeling
While the previous level utilized ngram frequency, Structured Topic Modeling (STM) finds latent topics within a document via co-occurence of tokens. So with this approach, we are letting the model dictate the topics it forms. From here, we can utilize the topic proportions that this model generates in place of the tf-idf metric used in level 1. In order to produce label predictions, we would first consider the best number of topics for K in our STMs, then do cluster analysis, and finally use a KNN supervised model to assess the performance of these models.

### Level 3 Models - OpenAI's ChatGPT Backend API (LLM utilization)
In this final level of model's we will be accessing ChatGPT through OpenAI's backend API to run our posts through. This means that we will be taking advantage of a Large Language model which we expect to have the greatest level of accuracy at the cost of control over model specifications as well as interpretability. While it would be possible to ask the model to provide reasoning for the answer it provides, there are a few problems that come up with doing this. For one, it would only really help with error tuning which we are not tackling in this project. Also, it would ramp up costs of using the API since we would be returning a lot more tokens in comparison to our current setup of getting our singular answer. 

The most important aspect of this level that will be reiterated upon is prompt engineering and API integration into a python script. The latter portion here is quite straight forward to accomplish but ensures that we can run ALL of our posts and receive some form of coding for each one. The former takes some trial and error given that we want to be both succinct in the instructions given to the LLM but also provide enough context for it to make an accurate prediction.
