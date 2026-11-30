#install.packages(c("shiny", "e1071", "tm", "bslib"))



# 1. LOAD REQUIRED PACKAGES

library(shiny)
library(e1071)
library(tm)
library(bslib)


# 2. LOAD SAVED MODEL

model_bundle <- readRDS("sms_model.rds")

model <- model_bundle$model
freq_terms <- model_bundle$freq_terms
feature_names <- model_bundle$feature_names


# 3. USER INTERFACE


ui <- navbarPage(
  
  title = "SMS Guard",
  
  theme = bs_theme(
    version = 5,
    bg = "#F5F7FB",
    fg = "#172033",
    primary = "#3157D5",
    base_font = font_google("Inter")
  ),
  
  header = tags$head(
    tags$style(HTML("

      body {
        background-color: #F5F7FB;
      }

      .main-container {
        max-width: 950px;
        margin: 45px auto;
      }

      .app-card {
        background: white;
        padding: 35px;
        border-radius: 18px;
        box-shadow: 0 5px 25px rgba(0,0,0,0.06);
        margin-bottom: 25px;
      }

      .subtitle {
        color: #68738A;
        margin-bottom: 25px;
      }

      .btn-primary {
        background-color: #3157D5;
        border-color: #3157D5;
        border-radius: 9px;
        padding: 11px 20px;
        font-weight: 600;
      }

      .btn-primary:hover {
        background-color: #2445B5;
      }

      .btn {
        border-radius: 8px;
      }

      .result-card {
        padding: 25px;
        border-radius: 13px;
        margin-top: 25px;
      }

      .ham {
        background: #E8F7EE;
        color: #176B3A;
      }

      .spam {
        background: #FDECEC;
        color: #B42318;
      }

      .probability-bar {
        height: 10px;
        background: #E5E7EB;
        border-radius: 10px;
        overflow: hidden;
        margin-top: 7px;
      }

      .probability-fill {
        height: 100%;
        border-radius: 10px;
      }

      .about-card {
        background: white;
        padding: 25px;
        border-radius: 14px;
        margin-bottom: 18px;
        box-shadow: 0 3px 15px rgba(0,0,0,0.04);
      }

      .nav-link {
        font-weight: 600;
      }

      .stat-box {
        background: #F5F7FB;
        padding: 20px;
        border-radius: 12px;
        text-align: center;
        margin-bottom: 15px;
      }

    "))
  ),
  
  
  # DETECTOR TAB

  
  tabPanel(
    "Detector",
    
    div(
      class = "main-container",
      
      div(
        class = "app-card",
        
        h1("SMS Spam Detector"),
        
        p(
          class = "subtitle",
          "Check whether an SMS message is legitimate or spam."
        ),
        
        textAreaInput(
          "message",
          "Enter your SMS message",
          placeholder = "Paste or type your message here...",
          rows = 5,
          width = "100%"
        ),
        
        textOutput("character_count"),
        
        br(),
        
        fluidRow(
          column(
            6,
            actionButton(
              "check",
              "Check Message",
              class = "btn-primary",
              width = "100%"
            )
          ),
          
          column(
            6,
            actionButton(
              "clear",
              "Clear Message",
              class = "btn-default",
              width = "100%"
            )
          )
        ),
        
        br(),
        
        h5("Try an example"),
        
        fluidRow(
          column(
            6,
            actionButton(
              "ham_example",
              "Try HAM Example",
              class = "btn-success",
              width = "100%"
            )
          ),
          
          column(
            6,
            actionButton(
              "spam_example",
              "Try SPAM Example",
              class = "btn-danger",
              width = "100%"
            )
          )
        ),
        
        uiOutput("result")
      )
    )
  ),
  
  
  # ==========================================================
  # BULK CHECKER TAB
  # ==========================================================
  
  tabPanel(
    "Bulk Checker",
    
    div(
      class = "main-container",
      
      div(
        class = "app-card",
        
        h2("Bulk SMS Checker"),
        
        p(
          class = "subtitle",
          "Check up to five SMS messages at once."
        ),
        
        h4("Option 1: Enter messages"),
        
        p(
          "Enter one message in each box. Leave unused boxes empty."
        ),
        
        textAreaInput(
          "bulk_message_1",
          "Message 1",
          rows = 2,
          width = "100%"
        ),
        
        textAreaInput(
          "bulk_message_2",
          "Message 2",
          rows = 2,
          width = "100%"
        ),
        
        textAreaInput(
          "bulk_message_3",
          "Message 3",
          rows = 2,
          width = "100%"
        ),
        
        textAreaInput(
          "bulk_message_4",
          "Message 4",
          rows = 2,
          width = "100%"
        ),
        
        textAreaInput(
          "bulk_message_5",
          "Message 5",
          rows = 2,
          width = "100%"
        ),
        
        hr(),
        
        h4("Option 2: Upload a CSV file"),
        
        p(
          "Your CSV file must contain a column named Message and five messages."
        ),
        
        fileInput(
          "bulk_file",
          "Choose CSV file",
          accept = ".csv",
          width = "100%"
        ),
        
        br(),
        
        fluidRow(
          column(
            6,
            actionButton(
              "check_bulk",
              "Check Messages",
              class = "btn-primary",
              width = "100%"
            )
          ),
          
          column(
            6,
            actionButton(
              "clear_bulk",
              "Clear",
              class = "btn-default",
              width = "100%"
            )
          )
        ),
        
        br(),
        
        h4("Classification Results"),
        
        tableOutput("bulk_results")
      )
    )
  ),
  
  
  # ==========================================================
  # HISTORY TAB
  # ==========================================================
  
  tabPanel(
    "History",
    
    div(
      class = "main-container",
      
      div(
        class = "app-card",
        
        h2("Message History"),
        
        p(
          class = "subtitle",
          "Review messages classified during your current session."
        ),
        
        downloadButton(
          "download_history",
          "Download CSV",
          class = "btn-primary"
        ),
        
        br(),
        br(),
        
        tableOutput("history_table")
      )
    )
  ),
  
  
  # ==========================================================
  # STATISTICS TAB
  # ==========================================================
  
  tabPanel(
    "Statistics",
    
    div(
      class = "main-container",
      
      div(
        class = "app-card",
        
        h2("Classification Statistics"),
        
        p(
          class = "subtitle",
          "A summary of the messages checked during your current session."
        ),
        
        fluidRow(
          column(
            4,
            div(
              class = "stat-box",
              h5("Total Messages"),
              h2(textOutput("total_messages"))
            )
          ),
          
          column(
            4,
            div(
              class = "stat-box",
              h5("HAM Messages"),
              h2(textOutput("total_ham"))
            )
          ),
          
          column(
            4,
            div(
              class = "stat-box",
              h5("SPAM Messages"),
              h2(textOutput("total_spam"))
            )
          )
        ),
        
        h4("Message Classification"),
        
        plotOutput("statistics_plot")
      )
    )
  ),
  
  
  # ==========================================================
  # ABOUT TAB
  # ==========================================================
  
  tabPanel(
    "About",
    
    div(
      class = "main-container",
      
      div(
        class = "about-card",
        
        h2("About SMS Guard"),
        
        p(
          "SMS Guard is an SMS classification application
          developed to identify unwanted messages and
          distinguish them from normal messages."
        )
      ),
      
      div(
        class = "about-card",
        
        h3("How does it work?"),
        
        p(
          "The application uses a Naive Bayes classification
          model developed in R. It analyses words in a message
          and predicts whether it belongs to the HAM or SPAM class."
        ),
        
        tags$ul(
          tags$li("HAM: A normal or legitimate SMS message."),
          tags$li("SPAM: An unwanted or promotional SMS message.")
        )
      ),
      
      div(
        class = "about-card",
        
        h3("About the model"),
        
        p(
          "The model was trained using a labelled SMS dataset.
          Text preprocessing and word features were used to
          prepare messages before classification."
        )
      ),
      
      div(
        class = "about-card",
        
        h3("Important Notice"),
        
        p(
          "Avoid entering passwords, banking details or private messages."
        )
      )
    )
  )
)


# ============================================================
# 4. SERVER
# ============================================================

server <- function(input, output, session) {
  
  
  # ----------------------------------------------------------
  # CREATING MESSAGE HISTORY
  # ----------------------------------------------------------
  
  history_data <- reactiveVal(
    data.frame(
      Date = character(),
      Message = character(),
      Prediction = character(),
      HAM_Probability = numeric(),
      SPAM_Probability = numeric(),
      stringsAsFactors = FALSE
    )
  )
  
  
  # ----------------------------------------------------------
  # STORING SINGLE MESSAGE RESULT
  # ----------------------------------------------------------
  
  prediction_result <- reactiveVal(NULL)
  
  
  # ----------------------------------------------------------
  # STORING BULK RESULTS
  # ----------------------------------------------------------
  
  bulk_result <- reactiveVal(NULL)
  
  
  # ----------------------------------------------------------
  # FUNCTION TO CLASSIFY MESSAGES
  # ----------------------------------------------------------
  
  classify_messages <- function(messages) {
    
    messages <- trimws(as.character(messages))
    
    # Cleaning the messages
    
    corpus <- VCorpus(VectorSource(messages))
    
    corpus_clean <- tm_map(
      corpus,
      content_transformer(tolower)
    )
    
    corpus_clean <- tm_map(
      corpus_clean,
      removePunctuation
    )
    
    corpus_clean <- tm_map(
      corpus_clean,
      removeWords,
      stopwords("english")
    )
    
    corpus_clean <- tm_map(
      corpus_clean,
      stripWhitespace
    )
    
    
    # Creating word features
    
    dtm_new <- DocumentTermMatrix(
      corpus_clean,
      control = list(dictionary = freq_terms)
    )
    
    message_matrix <- as.matrix(dtm_new)
    
    colnames(message_matrix) <- make.names(
      freq_terms,
      unique = TRUE
    )
    
    
    # Converting word counts into Yes and No
    
    new_features <- as.data.frame(
      ifelse(message_matrix > 0, "Yes", "No")
    )
    
    
    # Matching training data columns
    
    new_features <- new_features[
      ,
      feature_names,
      drop = FALSE
    ]
    
    
    # Converting features into factors
    
    new_features[] <- lapply(
      new_features,
      factor,
      levels = c("No", "Yes")
    )
    
    
    # Predicting message category
    
    prediction <- predict(
      model,
      newdata = new_features,
      type = "class"
    )
    
    probabilities <- predict(
      model,
      newdata = new_features,
      type = "raw"
    )
    
    
    # Returning predictions and probabilities
    
    results <- data.frame(
      Message = messages,
      Prediction = toupper(as.character(prediction)),
      HAM_Probability = round(
        probabilities[, "ham"] * 100,
        2
      ),
      SPAM_Probability = round(
        probabilities[, "spam"] * 100,
        2
      ),
      stringsAsFactors = FALSE
    )
    
    return(results)
    
  }
  
  
  # ----------------------------------------------------------
  # FUNCTION TO ADD RESULTS TO HISTORY
  # ----------------------------------------------------------
  
  add_to_history <- function(results) {
    
    new_records <- data.frame(
      Date = rep(
        as.character(Sys.time()),
        nrow(results)
      ),
      
      Message = results$Message,
      
      Prediction = results$Prediction,
      
      HAM_Probability = results$HAM_Probability,
      
      SPAM_Probability = results$SPAM_Probability,
      
      stringsAsFactors = FALSE
    )
    
    history_data(
      rbind(history_data(), new_records)
    )
    
  }
  
  
  # ==========================================================
  # SINGLE MESSAGE DETECTOR
  # ==========================================================
  
  
  # Character counter
  
  output$character_count <- renderText({
    
    paste(
      nchar(input$message),
      "characters"
    )
    
  })
  
  
  # HAM example
  
  observeEvent(input$ham_example, {
    
    updateTextAreaInput(
      session,
      "message",
      value = "Hey, are we still meeting tomorrow? Let me know."
    )
    
    prediction_result(NULL)
    
  })
  
  
  # SPAM example
  
  observeEvent(input$spam_example, {
    
    updateTextAreaInput(
      session,
      "message",
      value = "Congratulations! You have won 10000 shillings. Call now to claim your prize!"
    )
    
    prediction_result(NULL)
    
  })
  
  
  # Clear button
  
  observeEvent(input$clear, {
    
    updateTextAreaInput(
      session,
      "message",
      value = ""
    )
    
    prediction_result(NULL)
    
  })
  
  
  # CLASSIFYING SINGLE SMS
  
  observeEvent(input$check, {
    
    req(nzchar(trimws(input$message)))
    
    results <- classify_messages(input$message)
    
    # Storing prediction
    
    prediction_result(
      list(
        prediction = tolower(results$Prediction[1]),
        ham = results$HAM_Probability[1],
        spam = results$SPAM_Probability[1]
      )
    )
    
    # Adding message to history
    
    add_to_history(results)
    
  })
  
  
  # DISPLAYING SINGLE MESSAGE RESULTS
  
  output$result <- renderUI({
    
    result <- prediction_result()
    
    req(result)
    
    if (result$prediction == "spam") {
      
      div(
        class = "result-card spam",
        
        h2("SPAM MESSAGE"),
        
        p(
          "This message is likely to be unwanted or promotional."
        ),
        
        h4(
          paste0(
            "Spam probability: ",
            round(result$spam, 2),
            "%"
          )
        ),
        
        hr(),
        
        strong("HAM probability"),
        
        div(
          class = "probability-bar",
          
          div(
            class = "probability-fill",
            style = paste0(
              "width:", result$ham,
              "%; background:#16A34A;"
            )
          )
        ),
        
        br(),
        
        strong("SPAM probability"),
        
        div(
          class = "probability-bar",
          
          div(
            class = "probability-fill",
            style = paste0(
              "width:", result$spam,
              "%; background:#DC2626;"
            )
          )
        )
      )
      
    } else {
      
      div(
        class = "result-card ham",
        
        h2("HAM MESSAGE"),
        
        p(
          "This appears to be a normal SMS message."
        ),
        
        h4(
          paste0(
            "HAM probability: ",
            round(result$ham, 2),
            "%"
          )
        ),
        
        hr(),
        
        strong("HAM probability"),
        
        div(
          class = "probability-bar",
          
          div(
            class = "probability-fill",
            style = paste0(
              "width:", result$ham,
              "%; background:#16A34A;"
            )
          )
        ),
        
        br(),
        
        strong("SPAM probability"),
        
        div(
          class = "probability-bar",
          
          div(
            class = "probability-fill",
            style = paste0(
              "width:", result$spam,
              "%; background:#DC2626;"
            )
          )
        )
      )
      
    }
    
  })
  
  
  # ==========================================================
  # BULK MESSAGE CHECKER
  # ==========================================================
  
  
  # CHECKING MULTIPLE MESSAGES
  
  observeEvent(input$check_bulk, {
    
    # Checking whether a CSV file was uploaded
    
    if (!is.null(input$bulk_file)) {
      
      uploaded_data <- tryCatch(
        
        read.csv(
          input$bulk_file$datapath,
          stringsAsFactors = FALSE
        ),
        
        error = function(e) NULL
        
      )
      
      
      # Checking whether the file was read
      
      if (is.null(uploaded_data)) {
        
        showNotification(
          "Unable to read the CSV file.",
          type = "error"
        )
        
        return()
        
      }
      
      
      # Checking for Message column
      
      if (!"Message" %in% names(uploaded_data)) {
        
        showNotification(
          "Your CSV file must contain a column named Message.",
          type = "error"
        )
        
        return()
        
      }
      
      
      messages <- trimws(
        as.character(uploaded_data$Message)
      )
      
    } else {
      
      # Getting messages entered by the user
      
      messages <- c(
        input$bulk_message_1,
        input$bulk_message_2,
        input$bulk_message_3,
        input$bulk_message_4,
        input$bulk_message_5
      )
      
      messages <- trimws(as.character(messages))
      
    }
    
    
    # Removing empty messages
    
    messages <- messages[
      !is.na(messages) & messages != ""
    ]
    
    
    # Checking whether messages were entered
    
    if (length(messages) == 0) {
      
      showNotification(
        "Please enter or upload at least one message.",
        type = "error"
      )
      
      return()
      
    }
    
    
    # Limiting the number of messages to five
    
    if (length(messages) > 5) {
      
      showNotification(
        "You can only check up to five messages at a time.",
        type = "error"
      )
      
      return()
      
    }
    
    
    # Classifying messages
    
    results <- classify_messages(messages)
    
    
    # Saving bulk results
    
    bulk_result(results)
    
    
    # Adding results to history
    
    add_to_history(results)
    
    
    # Showing success message
    
    showNotification(
      paste(
        nrow(results),
        "messages classified successfully."
      ),
      type = "message"
    )
    
  })
  
  
  # DISPLAYING BULK RESULTS
  
  output$bulk_results <- renderTable({
    
    req(bulk_result())
    
    bulk_result()
    
  }, striped = TRUE, bordered = TRUE, hover = TRUE)
  
  
  # CLEARING BULK INPUTS
  
  observeEvent(input$clear_bulk, {
    
    updateTextAreaInput(session, "bulk_message_1", value = "")
    updateTextAreaInput(session, "bulk_message_2", value = "")
    updateTextAreaInput(session, "bulk_message_3", value = "")
    updateTextAreaInput(session, "bulk_message_4", value = "")
    updateTextAreaInput(session, "bulk_message_5", value = "")
    
    bulk_result(NULL)
    
    showNotification(
      "Bulk checker cleared.",
      type = "message"
    )
    
  })
  
  
  # ==========================================================
  # MESSAGE HISTORY
  # ==========================================================
  
  output$history_table <- renderTable({
    
    history_data()
    
  }, striped = TRUE, bordered = TRUE, hover = TRUE)
  
  
  # ==========================================================
  # STATISTICS
  # ==========================================================
  
  output$total_messages <- renderText({
    
    nrow(history_data())
    
  })
  
  
  output$total_ham <- renderText({
    
    sum(history_data()$Prediction == "HAM")
    
  })
  
  
  output$total_spam <- renderText({
    
    sum(history_data()$Prediction == "SPAM")
    
  })
  
  
  # ==========================================================
  # STATISTICS CHART
  # ==========================================================
  
  output$statistics_plot <- renderPlot({
    
    counts <- table(
      factor(
        history_data()$Prediction,
        levels = c("HAM", "SPAM")
      )
    )
    
    barplot(
      counts,
      col = c("#16A34A", "#DC2626"),
      main = "HAM vs SPAM Messages",
      xlab = "Message Category",
      ylab = "Number of Messages",
      ylim = c(0, max(1, counts) * 1.2)
    )
    
  })
  
  
  # ==========================================================
  # DOWNLOADING HISTORY
  # ==========================================================
  
  output$download_history <- downloadHandler(
    
    filename = function() {
      
      paste0(
        "sms_results_",
        Sys.Date(),
        ".csv"
      )
      
    },
    
    content = function(file) {
      
      write.csv(
        history_data(),
        file,
        row.names = FALSE
      )
      
    }
    
  )
  
}


# ============================================================
# 5. RUN APPLICATION
# ============================================================

shinyApp(ui = ui, server = server)

