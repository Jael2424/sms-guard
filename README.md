# SMS Guard

SMS Guard is an SMS classification application built using R and Shiny. It uses a Naive Bayes machine learning model to identify messages as either HAM (legitimate messages) or SPAM (unwanted messages).

## Features

- Classifies individual SMS messages as HAM or SPAM.
- Checks multiple messages at once.
- Supports CSV uploads for bulk classification.
- Displays classification probabilities.
- Keeps a session history of classified messages.
- Provides summary statistics and visualisations.
- Allows users to download classification history.

## Technologies Used

- R
- Shiny
- Naive Bayes
- Text mining
- Machine learning
- Bootstrap

## Model

The application uses a trained Naive Bayes model saved as `sms_model.rds`.

## Live Application

[Open SMS Guard](https://sms-guard-app.shinyapps.io/sms-spam-detector/)

## Running Locally

1. Clone this repository.
2. Open the project folder in RStudio.
3. Install the required R packages.
4. Run the application using:

```r
shiny::runApp()
```

## Author

Jael W
