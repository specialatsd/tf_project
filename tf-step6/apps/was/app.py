from fastapi import FastAPI

app = FastAPI()

@app.get("/")
def home():
    return {"msg":"홈페이지"}
