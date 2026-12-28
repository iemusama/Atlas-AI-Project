# Atlas AI

A small Python assistant that answers UK immigration guidance questions.

I built this while learning Python and basic NLP ideas. It reads the question, works out what the user is asking about, and replies with guidance from the data in the repo. There is a simple web frontend and a CLI mode.

## Run it

```bash
pip install -r requirements.txt
python start.py
```

Copy `.env.example` to `.env` and add your own API keys if you want the AI features. Without keys, parts of the app still run with the local data.

## Folders

- `src/` main application code
- `frontend/` web pages
- `data/` guidance data used by the app
- `tests/` basic tests
- `training/` and `evaluation/` experiments I tried while building it

This was a learning project, not a production service. Immigration rules change, so answers should always be checked against official sources.
