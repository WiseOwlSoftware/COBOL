           DISPLAY "1 " X1, Y1.
           DISPLAY "2 " "A"   &   "B".
           DISPLAY "3 " "Q""R".
           DISPLAY "4 " LX-LX.
           DISPLAY "5 " TX-TX.
           DISPLAY "6 " DEL-W6.
           DISPLAY "7 " K5
       >>DEFINE ZV AS 1
               K6.
           DISPLAY "8 " S1; T1.
           IF PQ = N"P""Q" DISPLAY "9 pq"
           ELSE DISPLAY "9 not matched".
           DISPLAY "10 " "D" & "C".
           DISPLAY "11 " aa-w.
           DISPLAY "12 " "abc" "ABC".
           IF NAB = N"ab" DISPLAY "13 kept"
           ELSE DISPLAY "13 changed".
           DISPLAY "14 " PA PB.
           DISPLAY "16 " PB PA.
           DISPLAY "17 " LA-LX TX-TB.
           DISPLAY "18 " PX-LX.
           MOVE NX"004A" TO NJ.
           IF NJ = N"z" DISPLAY "19 matched"
           ELSE DISPLAY "19 not matched".
           DISPLAY "20 " WW1 WW2.
           DISPLAY "21 " X1 X1 Y1.
