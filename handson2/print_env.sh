#!/bin/bash

   if [ -z "$HELLO" ]; then
       echo "the env var 'HELLO' isn't set"
   else
       echo "The value of 'HELLO' is: $HELLO"
   fi
