# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Development Commands

### Running the Application
```bash
# Quick start (recommended)
./run.sh

# Manual start
cd backend && uv run uvicorn app:app --reload --port 8000
```

### Dependencies
```bash
# Install all dependencies
uv sync

# Install new package
uv add package_name
```

### Environment Setup
Create `.env` file with:
```
ANTHROPIC_API_KEY=your_api_key_here
```

## Architecture Overview

This is a **Retrieval-Augmented Generation (RAG) system** for querying course materials using semantic search and AI responses.

### Core Architecture Pattern

The system follows a **tool-based RAG architecture** where Claude autonomously decides when to perform semantic search:

1. **RAG System** (`rag_system.py`) - Main orchestrator that coordinates all components
2. **Tool Manager** (`search_tools.py`) - Manages Claude's access to search capabilities  
3. **AI Generator** (`ai_generator.py`) - Handles Claude API interactions with tool support
4. **Vector Store** (`vector_store.py`) - ChromaDB interface with dual collections:
   - `course_catalog` - Course metadata for course name resolution
   - `course_content` - Chunked course content for semantic search

### Document Processing Pipeline

Documents follow a structured format and processing pipeline:

1. **Expected Format** (in `/docs/`):
   ```
   Course Title: [title]
   Course Link: [url]  
   Course Instructor: [instructor]
   
   Lesson 1: [lesson title]
   Lesson Link: [lesson url]
   [lesson content]
   
   Lesson 2: [lesson title]
   ...
   ```

2. **Processing Steps** (`document_processor.py`):
   - Extracts metadata from first 3-4 lines
   - Parses lessons using regex: `^Lesson\s+(\d+):\s*(.+)$`
   - Chunks content using sentence-based splitting with overlap
   - Adds contextual prefixes to chunks for better search

### Key Data Models

- **Course** - Contains title, instructor, lessons list
- **Lesson** - Lesson number, title, optional link
- **CourseChunk** - Text chunk with course/lesson metadata for vector storage

### Session Management

- **In-memory sessions** track conversation history
- **Configurable history limit** (default: 2 messages)
- **Session IDs** auto-generated, maintained across requests

### Search Strategy

The system uses **intelligent search routing**:
- Claude analyzes queries to determine if course-specific search is needed
- **CourseSearchTool** performs semantic course name matching and content search
- **Smart filtering** by course name and/or lesson number
- **Source tracking** for UI display

### Frontend Architecture

- **Vanilla HTML/CSS/JS** with no frameworks
- **Real-time chat interface** with loading states
- **Collapsible sources** display with search result attribution
- **Course statistics sidebar** showing available courses

## Configuration

All settings centralized in `config.py`:
- **Chunk size**: 800 characters with 100-character overlap
- **Embedding model**: all-MiniLM-L6-v2
- **Claude model**: claude-sonnet-4-20250514
- **Search results**: 5 maximum per query

## Development Notes

### Adding New Course Documents
- Place `.txt`, `.pdf`, or `.docx` files in `/docs/`
- Follow the expected format for proper metadata extraction
- App auto-loads documents on startup, skipping duplicates

### Error Handling
- Frontend shows "Query failed" for any 500 responses
- Backend returns structured error messages via HTTPException
- Vector search gracefully handles missing courses/lessons

### Tool System Extension
Implement new tools by:
1. Extending `Tool` abstract class in `search_tools.py`
2. Implementing `get_tool_definition()` and `execute()` methods
3. Registering with `ToolManager.register_tool()`
- always use uv to run the server do not use pip directly.
- make sure to use uv to add all dependencies
- use uv to run Python files