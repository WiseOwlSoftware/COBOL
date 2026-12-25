      *>--- conformance-case
      *> id: function_argument_words_as_data_names_2023
      *> rules: [SR-8.10-T1.1, SR-8.10-T1.2, SR-8.10-T1.14,
      *>    SR-8.10-T1.20, SR-8.10-T2.6, SR-8.10-T2.25, SR-8.10-T3.16,
      *>    SR-8.10-T3.24]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.10. A context-sensitive word is a keyword where the
      *> general format permits it; "otherwise it is treated as a
      *> user-defined word". The words are ACTIVATING, CURRENT, STACK
      *> and TOP-LEVEL of the MODULE-NAME function, and ANUM, BYTE,
      *> NAT and HEX of the CONVERT function. Each names a data item here and
      *> is also written as the keyword of its function.
      *> As data items the first seven have the values A to G, which the
      *> first line shows.
      *> As keywords: in the first program of the run unit ACTIVATING
      *> gives a single space (§2023:15.65.4 RV5), CURRENT and
      *> TOP-LEVEL name the same runtime element (RV7, RV10), and the
      *> first entry of the list of STACK is the name that CURRENT
      *> gives (RV9). None of the four results is the value of the item
      *> of that name. The hexadecimal digits of the characters of ANUM
      *> (§2023:15.19.4) give the same characters again as BYTE, and
      *> the digits of the item NAT are those of another national item
      *> with the same value and not those of one with another value.
      *> HEX is an item with the digits 41, and in FUNCTION CONVERT
      *> (HEX HEX BYTE) the first HEX is that item and the second the
      *> source format: the result is the one byte X"41"
      *> (§2023:15.19.4 RV5). The last line shows the item.
      *> Fails if one of the words is reserved outside its function
      *> (the entry is refused), if a reference to the item finds
      *> another value, or if the word in the function is taken as the
      *> data item of that name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BCTXW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ACTIVATING PIC X VALUE "A".
       01  CURRENT PIC X VALUE "B".
       01  STACK PIC X VALUE "C".
       01  TOP-LEVEL PIC X VALUE "D".
       01  ANUM PIC X VALUE "E".
       01  BYTE PIC X VALUE "F".
       01  NAT PIC N USAGE NATIONAL VALUE N"G".
       01  N-SAME PIC N USAGE NATIONAL VALUE N"G".
       01  N-OTHER PIC N USAGE NATIONAL VALUE N"H".
       01  HEX PIC X(2) VALUE "41".
       01  NAME-CURRENT PIC X(250).
       01  NAME-OTHER PIC X(250).
       01  NAME-LIST PIC X(250).
       01  D-1 PIC X(40).
       01  D-2 PIC X(40).
       01  D-3 PIC X(40).
       01  SHOWN PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           IF NAT = N"G" MOVE "G" TO SHOWN ELSE MOVE "?" TO SHOWN
           END-IF
           DISPLAY ACTIVATING CURRENT STACK TOP-LEVEL ANUM BYTE SHOWN
           IF FUNCTION MODULE-NAME (ACTIVATING) = SPACE
               DISPLAY "ACTIVATING KEYWORD"
           ELSE DISPLAY "ACTIVATING LOST" END-IF
           MOVE FUNCTION MODULE-NAME (CURRENT) TO NAME-CURRENT
           IF NAME-CURRENT NOT = CURRENT AND NAME-CURRENT NOT = SPACES
               DISPLAY "CURRENT KEYWORD"
           ELSE DISPLAY "CURRENT LOST" END-IF
           MOVE FUNCTION MODULE-NAME (TOP-LEVEL) TO NAME-OTHER
           IF NAME-OTHER = NAME-CURRENT DISPLAY "TOP-LEVEL KEYWORD"
           ELSE DISPLAY "TOP-LEVEL LOST" END-IF
           MOVE FUNCTION MODULE-NAME (STACK) TO NAME-LIST
           MOVE SPACES TO NAME-OTHER
           UNSTRING NAME-LIST DELIMITED BY ";" INTO NAME-OTHER
           IF NAME-OTHER = NAME-CURRENT DISPLAY "STACK KEYWORD"
           ELSE DISPLAY "STACK LOST" END-IF
           MOVE FUNCTION CONVERT (ANUM ANUM ANUM HEX) TO D-1
           IF FUNCTION CONVERT (FUNCTION TRIM (D-1) HEX BYTE) = ANUM
               DISPLAY "ANUM AND BYTE KEYWORDS"
           ELSE DISPLAY "ANUM OR BYTE LOST" END-IF
           MOVE FUNCTION CONVERT (NAT NAT ANUM HEX) TO D-1
           MOVE FUNCTION CONVERT (N-SAME NAT ANUM HEX) TO D-2
           MOVE FUNCTION CONVERT (N-OTHER NAT ANUM HEX) TO D-3
           IF D-1 = D-2 AND D-1 NOT = D-3 DISPLAY "NAT KEYWORD"
           ELSE DISPLAY "NAT LOST" END-IF
           IF FUNCTION CONVERT (HEX HEX BYTE) = X"41"
               DISPLAY "HEX KEYWORD"
           ELSE DISPLAY "HEX LOST" END-IF
           DISPLAY HEX
           STOP RUN.
