FROM python:3.12-slim
COPY requirements.txt /
RUN pip install --require-hashes -r requirements.txt
COPY app.py policy.txt /
CMD ["uvicorn","app:app","--host","0.0.0.0"]
