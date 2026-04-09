Simple Banking App with Student Portfolio

This project has two small web applications that work together using Docker.

The student portfolio is the frontend. It shows a simple webpage and has a link that opens the banking system.

The banking backend is built with Python and Flask. It handles all banking actions like creating accounts, logging in, depositing money, withdrawing money, and showing the account balance.

Features

Banking Backend

Register a new user

Login to an account

View account balance

Deposit money

Withdraw money

Student Portfolio

Simple portfolio webpage

Link that opens the banking application

Running the Application

Run the containers with:

docker compose up --build -d

Then open:

Frontend:

http://localhost:3000

Banking app:

http://localhost:5000
Stopping the Application

Stop the containers with:

docker compose down -v

Clean unused Docker images with:

docker system prune -a