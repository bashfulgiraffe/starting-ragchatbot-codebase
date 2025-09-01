# RAG System Query Processing Flow

```
┌─────────────────┐
│   Frontend      │
│   (script.js)   │
└─────────┬───────┘
          │ 1. User types query
          │ 2. sendMessage() called
          │ 3. POST /api/query
          ▼
┌─────────────────┐
│   FastAPI       │
│   (app.py)      │
│ query_documents │
└─────────┬───────┘
          │ 4. Create/get session
          │ 5. Call rag_system.query()
          ▼
┌─────────────────┐
│   RAG System    │
│ (rag_system.py) │
│     query()     │
└─────────┬───────┘
          │ 6. Get conversation history
          │ 7. Call ai_generator with tools
          ▼
┌─────────────────┐
│  AI Generator   │
│(ai_generator.py)│
│generate_response│
└─────────┬───────┘
          │ 8. Build system prompt
          │ 9. Call Claude API with tools
          ▼
┌─────────────────┐
│   Claude API    │
│  (Anthropic)    │
└─────────┬───────┘
          │ 10. Decides to use search tool
          │ 11. Returns tool_use response
          ▼
┌─────────────────┐
│  Tool Manager   │
│(search_tools.py)│
└─────────┬───────┘
          │ 12. execute_tool() called
          │ 13. CourseSearchTool.execute()
          ▼
┌─────────────────┐
│  Vector Store   │
│(vector_store.py)│
│   ChromaDB      │
└─────────┬───────┘
          │ 14. Semantic search
          │ 15. Return relevant chunks
          ▲
          │ 16. Format results with sources
┌─────────┴───────┐
│ Search Results  │
│   + Sources     │
└─────────┬───────┘
          │ 17. Back to Claude for final answer
          ▼
┌─────────────────┐
│   Claude API    │
│  (Final Call)   │
└─────────┬───────┘
          │ 18. Generate contextualized response
          ▼
┌─────────────────┐
│   RAG System    │
│ Update Session  │
└─────────┬───────┘
          │ 19. Store conversation history
          │ 20. Return (answer, sources)
          ▼
┌─────────────────┐
│   FastAPI       │
│ Return Response │
└─────────┬───────┘
          │ 21. HTTP Response with JSON
          ▼
┌─────────────────┐
│   Frontend      │
│ Display Answer  │
│ Show Sources    │
└─────────────────┘
```

## Key Components

- **Frontend**: HTML/CSS/JS chat interface
- **FastAPI**: Web server with CORS and static file serving
- **RAG System**: Main orchestrator coordinating all components
- **AI Generator**: Claude API integration with tool support
- **Tool Manager**: Manages and executes search tools
- **Vector Store**: ChromaDB for semantic search
- **Session Manager**: Conversation history tracking

## Data Flow

1. **User Query** → Frontend captures and sends to API
2. **API Processing** → Creates/manages session, delegates to RAG
3. **AI Decision** → Claude determines if search is needed
4. **Tool Execution** → Searches vector database if required
5. **Response Generation** → Claude creates final answer with context
6. **UI Update** → Frontend displays response with collapsible sources