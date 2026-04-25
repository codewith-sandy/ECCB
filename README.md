# E-Commerce Chatbot with Graph RAG & LLM

An IEEE-aligned e-commerce conversational assistant that combines Graph Retrieval-Augmented Generation (Graph RAG) with an LLM to improve factual accuracy, reduce hallucination, and provide intent-aware product recommendations.

## Key Features

- Semantic product knowledge graph in Neo4j
- Graph-aware retrieval (Cypher and vector retrieval chains)
- LLM-grounded response generation with contextual evidence
- FastAPI chat backend with `/chat` endpoint
- Responsive, minimal Streamlit chat UI

## Architecture (Graph RAG + LLM)

The system follows this workflow:

1. User submits a query in the chat interface.
2. Query intent is routed to graph-based tools.
3. Graph retrieval collects relevant context from Neo4j.
4. LLM generates grounded response using retrieved context.
5. UI shows final answer and optional retrieval context.

This mirrors the IEEE methodology: structured graph retrieval + generative language modeling for trustworthy e-commerce assistance.

## Project Structure

```text
E-chatbot-main/
  docker-compose.yml
  requirements.txt
  chatbot_backend/
    docker-compose.yaml
    ci_cd/docker/
    services/v1/
      main.py
      agents/
      chains/
      streamlit_app/
      utils/
    tools/
  ETL_pipelines/
    Dockerfile
    entrypoint.sh
    main_etl.py
  data/
  code/
```

## Python Compatibility (Important)

Use Python 3.10 or 3.11 for this repository.

- Python 3.14 is not compatible with parts of the current LangChain stack used in this project.
- On Windows, prefer `C:\Program Files\Python310\python.exe` if available.

## Prerequisites

- Python 3.10/3.11
- Docker and Docker Compose
- Neo4j instance running and reachable
- Ollama running locally with model `llama3.1`

## Environment Variables

Create a `.env` file in the repository root:

```env
NEO4J_URI=bolt://localhost:7687
NEO4J_USERNAME=neo4j
NEO4J_PASSWORD=your_password

# Used in vector retrieval chain
NEO4J_URL=bolt://localhost:7687
NEO4J_USER=neo4j

PRODUCT_CSV_FILE_PATH=data/Myntra_fashion_products1.csv
BRAND_CSV_FILE_PATH=data/Brands_id.csv

OPENAI_API_KEY=
BACKEND_URL=http://localhost:8000
```

## Install Dependencies (Windows)

From repository root:

```powershell
& "C:\Program Files\Python310\python.exe" -m pip install -r requirements.txt
& "C:\Program Files\Python310\python.exe" -m pip install -r chatbot_backend/services/v1/streamlit_app/requirements.txt
```

If you use another Python 3.10/3.11 interpreter, replace the path accordingly.

## Run ETL Pipeline

Loads product and brand CSV data into Neo4j:

```powershell
docker compose up --build
```

## Run Backend and UI Locally

### 1) Start FastAPI backend

```powershell
& "C:\Program Files\Python310\python.exe" -m uvicorn chatbot_backend.services.v1.main:app --host 0.0.0.0 --port 8000
```

### 2) Start Streamlit UI

Open a second terminal:

```powershell
$env:BACKEND_URL="http://localhost:8000"
& "C:\Program Files\Python310\python.exe" -m streamlit run chatbot_backend/services/v1/streamlit_app/app.py
```

UI default URL: `http://localhost:8501`

## API Contract

### Health

- `GET /`
- Returns service status

### Chat

- `POST /chat`
- Supports query parameters and/or JSON payload

Example payload:

```json
{
  "query": "Recommend products similar to running shoes under 3000",
  "show_steps": true
}
```

Response shape:

```json
{
  "response": {
    "output": "{\"Answer\":\"...\",\"Context\":[...]}",
    "intermediate_steps": []
  }
}
```

## Responsive UI Notes

The Streamlit app includes:

- Responsive layout for desktop and mobile
- Minimal design with clear visual hierarchy
- Optional retrieval context view for explainability
- Backend URL override and chat reset in sidebar

## Dataset

Primary CSV files in `data/`:

- `Myntra_fashion_products1.csv`
- `Brands_id.csv`

## Troubleshooting

- `streamlit is not recognized`:
  - Run Streamlit via Python module:
  - `& "C:\Program Files\Python310\python.exe" -m streamlit run chatbot_backend/services/v1/streamlit_app/app.py`

- `ModuleNotFoundError` with backend:
  - Ensure backend is started from repository root.
  - Ensure Python 3.10/3.11 is used.
  - Reinstall dependencies with the same interpreter used to run the app.

- Neo4j or model connection failures:
  - Verify `.env` values.
  - Confirm Neo4j and Ollama are running.

## Notes

- The project currently uses hybrid graph retrieval tools and an agent router for query handling.
- For production deployment, pin dependency versions in a dedicated lockfile and standardize a single Python runtime across all services.
