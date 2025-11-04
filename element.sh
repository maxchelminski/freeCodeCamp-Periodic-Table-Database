#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table --tuples-only -t --no-align -c"

ELEMENT_INFO(){
  #checking if argument is a number
  if [[ $1 =~ ^[0-9]+$ ]]
  then
    #Get symbol for argument that matches atomic_number
    ELEMENT_GIVEN=$($PSQL "SELECT atomic_number FROM elements WHERE atomic_number=$1")
    #if ELEMENT_GIVEN does not exist
    if [[ -z $ELEMENT_GIVEN ]]
    #Say element not found
    then
      echo "I could not find that element in the database."
    fi
  #checking if there is an argument
  elif [[ $1 ]]
  then
    #Get atomic_number for argument that matches symbol or name
    ELEMENT_GIVEN=$($PSQL "SELECT atomic_number FROM elements WHERE symbol='$1' OR name='$1'")
    #if ELEMENT_GIVEN does not exist
    if [[ -z $ELEMENT_GIVEN ]]
    #Say element not found
    then
      echo "I could not find that element in the database."
    fi
  #If no argument, ask for argument
  else
    echo "Please provide an element as an argument."
  fi
  if [[ $ELEMENT_GIVEN ]]
  then
    ELEMENT=$($PSQL "SELECT * FROM properties FULL JOIN elements USING (atomic_number) RIGHT JOIN types USING (type_id) WHERE atomic_number=$ELEMENT_GIVEN")
    echo $ELEMENT | while IFS="|" read TYPE_ID ATOMIC_NUMBER ATOMIC_MASS MELTING_POINT BOILING_POINT SYMBOL NAME TYPE
    do
      echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
    done
  fi
}

ELEMENT_INFO $1
