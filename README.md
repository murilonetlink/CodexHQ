# 🛡️ CodexHQ

Codex is an interactive R Shiny application designed to function as a S.H.I.E.L.D. tactical terminal. It integrates real-time superhero data with Generative AI to provide deep-dive character analysis and high-stakes combat simulations.

Developed for the Applications in R course, this project demonstrates API integration, reactive programming, and interactive data visualization.

## Features

1. Hero/Villain Codex

	- Search through a massive database of characters across multiple publishers (Marvel, DC, and more).

	- **Real-time Data:** Fetches biographies, first appearances, and official imagery via the SuperHero API.

	- **Interactive Powerstats:** Visualizes attributes like Intelligence, Strength, and Combat using Plotly bar charts.

	- **AI Tactical Briefing:** Uses the Google Gemini API to act as a military AI officer, analyzing raw data to provide a tactical "Threat Level" and "Tactical Profile."

2. Battle Simulator

	- Calculate "What-If" scenarios between any two characters.

	- **Combat Analysis:** The Gemini AI compares powerstats and lore to determine the most probable winner.

	- **Simulation Log:** Provides a detailed breakdown of the fight logic, considering strengths and weaknesses.

## Tech Stack

- **Language:** R
- **Framework:** Shiny
- **APIs:** SuperHero API (Character Lore & Stats)
- **Google Gemini API:** LLM Intelligence
- **Data Visualization:** Plotly
- **HTTP/JSON Handling:** httr, jsonlite

## ⚙️ Setup & Installation

### Prerequisites

Ensure you have R and the following packages installed:

```r
install.packages(c("shiny", "httr", "jsonlite", "plotly", "dplyr", "tidyr", "digest"))
```

### API Configuration

To run this terminal, you need your own API keys:

- **SuperHero API:** Log in at superheroapi.com to get your access-token.
- **Gemini API:** Get your key at Google AI Studio.

### Execution

Clone the repository:

```bash
git clone https://github.com/murilonetlink/CodexHQ.git
```

Open `app.R`.

Replace the placeholder variables at the top of the script:

```r
SUPERHERO_TOKEN <- "Your_Key"
GEMINI_API_KEY <- "Your_Key"
```

Run the app:

```r
shiny::runApp()
```

## User Interface Preview

The UI is designed with a "Cyber-Terminal" aesthetic, featuring:

- **Dark Mode Visuals:** Deep blue backgrounds with cyan neon accents.
- **Responsive Layout:** Sidebar for system status and main panel for data rendering.
- **Dynamic Modals:** Real-time feedback while the AI "calculates" combat probabilities.

## 📜 Disclaimer

Note from S.H.I.E.L.D. Command: This is a fan-made project for academic purposes.

Data provided by the SuperHero API. Character images and names are trademarks of their respective publishers (Marvel, DC Comics, etc.).
