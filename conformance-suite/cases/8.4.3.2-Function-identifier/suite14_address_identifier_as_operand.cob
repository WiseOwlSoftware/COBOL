*>--- conformance-case
*> id: suite14_address_identifier_as_operand
*> rules: [SR-8.4.3.2.3-8, SR-8.4.3.2.3-10, SR-14.9.13.3-7,
*>    GR-14.9.13.4-3, AR-15.14.3-1, AR-15.50.3-1, 2002-AR-15.39.2-1,
*>    2014-SR-8.4.2.2.2-10]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> An address-identifier is an identifier, so it can be a selection
      *> subject or object of EVALUATE and an argument of a function
      *> (§2002:15.39.2 AR1, §2014:8.4.2.2.2 SR10, §2023:14.9.13.3 SR7).
      *> P holds the address of B and Q that of A. In F the function
      *> receives the address of WX by value and gives back AT and the
      *> content of WX.
      *> In E the length of an address-identifier is that of a
      *> data-pointer; the size itself is the implementor's and is not
      *> shown.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S14ADDF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V-B PIC X(2) BASED.
       LINKAGE SECTION.
       01 L-P USAGE POINTER.
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING BY VALUE L-P RETURNING L-R.
           IF L-P = NULL
               MOVE "NULL" TO L-R
           ELSE
               SET ADDRESS OF V-B TO L-P
               MOVE "AT" TO L-R
               MOVE V-B TO L-R(3:2)
           END-IF.
           GOBACK.
       END FUNCTION S14ADDF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ADDM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION S14ADDF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X.
       01 B PIC X.
       01 WX PIC X(2) VALUE "QZ".
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       01  FN-RESULT PIC X(4).
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF B
           SET Q TO ADDRESS OF A
           EVALUATE ADDRESS OF A
             WHEN ADDRESS OF B DISPLAY "A B"
             WHEN ADDRESS OF A DISPLAY "A A"
             WHEN OTHER DISPLAY "A OTHER"
           END-EVALUATE
           EVALUATE P
             WHEN ADDRESS OF A DISPLAY "B A"
             WHEN ADDRESS OF B DISPLAY "B B"
             WHEN OTHER DISPLAY "B OTHER"
           END-EVALUATE
           EVALUATE ADDRESS OF B ALSO TRUE
             WHEN P ALSO ADDRESS OF A = ADDRESS OF A DISPLAY "C BOTH"
             WHEN OTHER DISPLAY "C OTHER"
           END-EVALUATE
           EVALUATE P
             WHEN Q DISPLAY "D Q"
             WHEN P DISPLAY "D P"
             WHEN OTHER DISPLAY "D OTHER"
           END-EVALUATE
           IF FUNCTION BYTE-LENGTH(ADDRESS OF A)
                   = FUNCTION BYTE-LENGTH(P)
               AND FUNCTION LENGTH(ADDRESS OF A)
                   = FUNCTION LENGTH(P)
               DISPLAY "E SAME"
             ELSE
               DISPLAY "E DIFFERENT"
           END-IF
           MOVE FUNCTION S14ADDF (ADDRESS OF WX) TO FN-RESULT
           DISPLAY "F " FN-RESULT
           STOP RUN.
       END PROGRAM S14ADDM.
