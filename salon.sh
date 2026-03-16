#! /bin/bash

PSQL="psql --username=postgres --dbname=salon -t --no-align -c"

echo -e "\n~~~~~ BRIAN'S SALON ~~~~~"

MAIN_MENU(){
  SERVICES=$($PSQL "Select * from services;")

  if [[ -z $1 ]]
  then
    echo -e "\nWelcome to our salon. How can we help you?"
  else
    echo $1
  fi
  for SERVICE in "$SERVICES"
  do
    echo "$SERVICE" | sed 's/|/) /'
  done

  read SERVICE_ID_SELECTED
  # if not a number or service, prompt user again
  if [[ "$SERVICE_ID_SELECTED" =~ ^[0-9]+$ ]]
  then
    # check if service exists
    SERVICE=$($PSQL "SELECT name from services where service_id=$SERVICE_ID_SELECTED;")
    if [[ -z $SERVICE ]]
    then
     # prompt user again
     MAIN_MENU "I could not find that service. How can I help you?"
    else
     # book user
     BOOK_USER "$SERVICE"
    fi
  else
    MAIN_MENU "I could not find that service. How can I help you?"
  fi
}

BOOK_USER(){
  # read first argument into service name
  SERVICE_NAME=$1;
  # ask for number
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE
  
  CUSTOMER_ID=$($PSQL "SELECT customer_id from customers where phone='$CUSTOMER_PHONE';")
  # if customer not found
  if [[ -z $CUSTOMER_ID ]]
  then
    # register customer
    echo -e "\nI don't have a record for that phone. What is your name?"
    read CUSTOMER_NAME
    # create user record
    INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone,name) VALUES('$CUSTOMER_PHONE','$CUSTOMER_NAME');")
    if [[ $INSERT_CUSTOMER_RESULT = "INSERT 0 1" ]]
    then
      # get customer id
      CUSTOMER_ID=$($PSQL "SELECT customer_id from customers where phone='$CUSTOMER_PHONE';")
    fi
  else
    CUSTOMER_NAME=$($PSQL "SELECT name from customers where customer_id='$CUSTOMER_ID';")
  fi
    
  # ask for appointment time
  echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
  read SERVICE_TIME
  # add appointment
  APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments (customer_id, service_id, time) VALUES ($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME');")
  if [[ $APPOINTMENT_RESULT = "INSERT 0 1" ]]
  then
    echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
  fi
}

MAIN_MENU