library(shiny)
library(httr)
library(jsonlite)
library(plotly)
library(dplyr)
library(tidyr)
library(markdown)

SUPERHERO_TOKEN <- "Your_key"
SUPERHERO_BASE_URL <- paste0("https://superheroapi.com/api/", SUPERHERO_TOKEN)
GEMINI_API_KEY <- "Your_Key"
GEMINI_URL <- paste0("https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=", GEMINI_API_KEY)


# API Gemini
call_gemini_api <- function(prompt_text) {
  body <- list(
    contents = list(
      parts = list(
        list(text = prompt_text)
      )
    )
  )
  
  response <- tryCatch({
    POST(
      url = GEMINI_URL,
      body = toJSON(body, auto_unbox = TRUE),
      add_headers("Content-Type" = "application/json")
    )
  }, error = function(e) {
    message("Erro na chamada da Gemini: ", e$message)
    return(NULL)
  })
  
  if (is.null(response) || http_status(response)$category != "Success") {
    return("Erro ao contactar a I.A. do CODEX. Verifique a chave da API e a conexão.")
  }
  
  json_response <- content(response, "parsed")
  
  if (!is.null(json_response$candidates[[1]]$content$parts[[1]]$text)) {
    return(json_response$candidates[[1]]$content$parts[[1]]$text)
  } else {
    return("A I.A. CODEX não retornou uma análise válida. Pode ser um bloqueio de segurança.")
  }
}

# Superhero API
get_character_data <- function(char_name) {
  if (is.null(char_name) || char_name == "") {
    return(list(error = "Nome do personagem não fornecido."))
  }
  
  # Busca do nome
  search_url <- paste0(SUPERHERO_BASE_URL, "/search/", URLencode(char_name))
  search_response <- tryCatch(GET(search_url), error = function(e) list(error = e$message))
  
  if (!is.null(search_response$error)) return(list(error = paste("Erro de conexão:", search_response$error)))
  if (http_status(search_response)$category != "Success") {
    return(list(error = "Falha na API. Verifique o Token de Acesso."))
  }
  
  search_data <- fromJSON(content(search_response, "text", encoding = "UTF-8"))
  
  if (search_data$response == "error" || is.null(search_data$results)) {
    return(list(error = paste("Indivíduo '", char_name, "' não encontrado.")))
  }
  
  char_id <- search_data$results$id[1]
  details_url <- paste0(SUPERHERO_BASE_URL, "/", char_id)
  details_response <- tryCatch(GET(details_url), error = function(e) list(error = e$message))
  
  if (!is.null(details_response$error)) return(list(error = paste("Erro de conexão:", details_response$error)))
  
  char_info <- fromJSON(content(details_response, "text", encoding = "UTF-8"))
  
  if (char_info$response == "error") {
    return(list(error = "Erro ao buscar detalhes do indivíduo."))
  }
  
  return(char_info)
}

# Tela
ui <- fluidPage(
  theme = "style.css",
  tags$nav(
    class = "navbar",
    tags$div(class = "logo", "CODEXHQ"),
    
    tags$div(
      class = "search-container",
      textInput("charName", label = NULL, placeholder = "Pesquisar personagem..."),
      actionButton("searchButton", "Buscar")
    ),
    
    tags$div(
      class = "nav-links",
      actionLink("nav_search", "Pesquisar"),
      actionLink("nav_battle", "Batalha")
    )
  ),
  
  tags$div(
    class = "main-content",
    uiOutput("mainUI")
  )
)


# server
server <- function(input, output, session) {
  
  rv <- reactiveValues(mode = "search")
  
  observeEvent(input$nav_search, { rv$mode <- "search" })
  observeEvent(input$nav_battle, { rv$mode <- "battle" })
  
  observeEvent(input$searchButton, { rv$mode <- "search" })
  
  apiData <- eventReactive(input$searchButton, {
    
    char_info <- get_character_data(input$charName)
    if (!is.null(char_info$error)) { return(list(error = char_info$error)) }
    
    gemini_prompt <- paste0(
      "Você é o 'CODEX', a I.A. de análise tática dos Vingadores. ",
      "Sua missão é gerar um 'Perfil Tático' e 'Análise de Ameaça'. ",
      "Seja direto, profissional e use um tom de 'inteligência artificial militar'. ",
      "Formate sua resposta usando Markdown (use títulos com `###`, listas com `*` e negrito com `**`).\n\n",
      "### DADOS BRUTOS ###\n",
      "NOME ALVO: ", char_info$name, "\n",
      "NOME REAL: ", char_info$biography$`full-name`, "\n",
      "ALINHAMENTO: ", char_info$biography$alignment, "\n",
      "--- POWERSTATS (0-100) ---",
      "Inteligência: ", char_info$powerstats$intelligence, "\n",
      "Força: ", char_info$powerstats$strength, "\n",
      "Velocidade: ", char_info$powerstats$speed, "\n",
      "Durabilidade: ", char_info$powerstats$durability, "\n",
      "Poder: ", char_info$powerstats$power, "\n",
      "Combate: ", char_info$powerstats$combat, "\n\n",
      "### PERFIL TÁTICO (Gerado por CODEX): ###"
    )
    
    gemini_analysis <- call_gemini_api(gemini_prompt)
    
    list(
      superhero = char_info,
      gemini = gemini_analysis
    )
  })
  
  
# Tela batalha
  battleData <- eventReactive(input$battleButton, {
    
    char1_info <- get_character_data(input$char1_name)
    char2_info <- get_character_data(input$char2_name)
    
    if (!is.null(char1_info$error)) return(list(error = char1_info$error))
    if (!is.null(char2_info$error)) return(list(error = char2_info$error))
    
    # <<< --- PROMPT MELHORADO --- >>>
    gemini_prompt <- paste0(
      "Você é o 'CODEX', a I.A. de análise tática dos Vingadores. ",
      "Sua missão é simular um combate entre dois indivíduos e determinar o vencedor. ",
      "Seja analítico, direto e use um tom de 'inteligência artificial militar'. ",
      "Considere seus poderes, inteligência e habilidades de combate. Justifique sua resposta. ",
      "Formate sua resposta usando Markdown. Comece com um título `### Vencedor: [Nome]` e depois justifique em parágrafos ou listas.\n\n",
      
      "### COMBATENTE 1: ", char1_info$name, " ###\n",
      "Alinhamento: ", char1_info$biography$alignment, "\n",
      "Inteligência: ", char1_info$powerstats$intelligence, ", Força: ", char1_info$powerstats$strength,
      ", Velocidade: ", char1_info$powerstats$speed, ", Durabilidade: ", char1_info$powerstats$durability,
      ", Poder: ", char1_info$powerstats$power, ", Combate: ", char1_info$powerstats$combat, "\n\n",
      
      "### COMBATENTE 2: ", char2_info$name, " ###\n",
      "Alinhamento: ", char2_info$biography$alignment, "\n",
      "Inteligência: ", char2_info$powerstats$intelligence, ", Força: ", char2_info$powerstats$strength,
      ", Velocidade: ", char2_info$powerstats$speed, ", Durabilidade: ", char2_info$powerstats$durability,
      ", Poder: ", char2_info$powerstats$power, ", Combate: ", char2_info$powerstats$combat, "\n\n",
      
      "### ANÁLISE DE COMBATE E VENCEDOR (Gerado por CODEX): ###"
    )
    
    gemini_analysis <- call_gemini_api(gemini_prompt)
    
    return(list(analysis = gemini_analysis))
  })
  
  
  output$mainUI <- renderUI({
    
    if (rv$mode == "search") {
      
      data <- apiData()
      
      if (is.null(data)) {
        return(
          tags$div(
            class = "welcome-card",
            h2("Bem-vindo ao CodexHQ"),
            p("Use a barra de pesquisa acima para encontrar seu personagem favorito.")
          )
        )
      }
      
      if (!is.null(data$error)) {
        return(
          tags$div(
            class = "welcome-card error",
            h3("Erro na Busca"),
            p(data$error)
          )
        )
      }
      
      return(
        tagList(
          tags$div(
            class = "results-container",
            tags$div(class = "left-panel", h1(data$superhero$name)),
            tags$div(
              class = "right-panel-card",
              tags$div(
                class = "card-header",
                h2(data$superhero$name),
                tags$span(class = "tag", data$superhero$biography$publisher)
              ),
              p(strong("Nome Real:"), data$superhero$biography$`full-name`),
              p(strong("Primeira Aparição:"), data$superhero$biography$`first-appearance`),
              p(strong("Alinhamento:"), data$superhero$biography$alignment),
              p(strong("Local de Nascimento:"), data$superhero$biography$`place-of-birth`),
              h4("Poderes e Habilidades"),
              plotlyOutput("powerstatsPlot"),
              hr(),
              h4("Análise Tática | I.A. CODEX"),
              uiOutput("geminiAnalysis")
            )
          )
        )
      )
      
    } else if (rv$mode == "battle") {
      return(
        tags$div(
          class = "battle-container",
          h2("Análise de Combate"),
          p("Selecione dois combatentes para a I.A. CODEX analisar o resultado."),
          tags$div(
            class = "battle-inputs",
            textInput("char1_name", label = NULL, placeholder = "Combatente 1..."),
            tags$span("VS"),
            textInput("char2_name", label = NULL, placeholder = "Combatente 2...")
          ),
          actionButton("battleButton", "INICIAR SIMULAÇÃO"),
          
          uiOutput("battleResultUI")
        )
      )
    }
    
  })
  
# Renderizar gráfico  
  output$powerstatsPlot <- renderPlotly({
    data <- apiData()
    if (is.null(data) || !is.null(data$error)) { return(NULL) }
    
    stats <- data$superhero$powerstats
    stats_df <- data.frame(Stat = names(stats), Value = unlist(stats)) %>%
      mutate(Value = as.numeric(Value)) %>%
      na.omit()
    
    bar_color <- "rgb(79, 70, 229)"; bg_color <- "rgba(0,0,0,0)"
    text_color <- "#e5e7eb"; grid_color <- "rgba(255, 255, 255, 0.1)"
    
    plot_ly(stats_df, x = ~Stat, y = ~Value, type = "bar", marker = list(color = bar_color)) %>%
      layout(
        title = "",
        xaxis = list(title = "", color = text_color, tickfont = list(color = text_color)),
        yaxis = list(title = "Nível (0-100)", color = text_color, gridcolor = grid_color),
        plot_bgcolor = bg_color, paper_bgcolor = bg_color,
        font = list(family = "Inter, sans-serif")
      )
  })
  
  output$geminiAnalysis <- renderUI({
    data <- apiData()
    if (!is.null(data) && !is.null(data$gemini)) {
      HTML(markdown::markdownToHTML(text = data$gemini, 
                                    options = c("fragment_only")))
    }
  })
  
  output$battleResultUI <- renderUI({
    
    data <- battleData() 
    
    if (is.null(data)) {
      return(p(class = "battle-status", "Aguardando simulação..."))
    }
    
    if (!is.null(data$error)) {
      return(
        tags$div(
          class = "battle-result error",
          h4("Erro na Simulação"),
          p(data$error)
        )
      )
    }
    
    if (!is.null(data$analysis)) {
      return(
        tags$div(
          class = "battle-result",
          h4("Resultado da Simulação"),
          HTML(markdown::markdownToHTML(text = data$analysis, 
                                        options = c("fragment_only")))
        )
      )
    }
  })
  
}

# Rodar
shinyApp(ui = ui, server = server)