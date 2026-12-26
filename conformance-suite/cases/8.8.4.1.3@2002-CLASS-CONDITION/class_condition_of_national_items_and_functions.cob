      *>--- conformance-case
      *> id: class_condition_of_national_items_and_functions
      *> rules: [2002-SR-8.8.4.1.3.2-3, 2014-SR-8.8.4.1.3.2-3,
      *>    SR-8.8.4.4.3-3, 2002-GR-8.8.4.1.3.3-2,
      *>    2014-GR-8.8.4.1.3.3-3, GR-8.8.4.4.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.3.2 SR3: without the NUMERIC phrase,
      *> "identifier-1 shall reference a data item whose usage is
      *> display or national.
      *> If identifier-1 is a function-identifier, it shall reference an
      *> alphanumeric or national function."
      *> Lines 1 to 4: a national item and the national function
      *> NATIONAL-OF, with letters (true) and with a digit (false).
      *> §2002:8.8.4.1.3.3 GR2 a) 1. a.: a numeric item of usage
      *> national is NUMERIC "if the presence or absence of an
      *> operational sign in the content of the data item referenced by
      *> identifier-1 is in agreement with the data description of
      *> identifier-1 and if the content, except for the operational
      *> sign, consists entirely of the characters 0, 1, 2, 3, ..., 9."
      *> The items are elements of national groups, which a MOVE of a
      *> national literal fills without regard to the elements.
      *> UN is PIC 9(3): 123 is numeric, 1B3 is not, 12- is not (a sign
      *> that is not described).
      *> SN is PIC S9(2) with a separate trailing sign: 12- is numeric,
      *> 123 is not (no sign), A2- is not.
      *> BOOLEAN "is true if the content of the data item referenced by
      *> identifier-1 consists entirely of the boolean values '0' and
      *> '1'": 101 is, 102 is not (§2002:8.8.4.1.3.3 GR2 e),
      *> §2014:8.8.4.1.3.3 GR3 e), §2023:8.8.4.4.4 GR3 e)).
      *> NA, a national alphabet, identifies the native national coded
      *> character set, and the letters ABC belong to it.
      *> Fails if BOOLEAN asks for alphanumeric zeros and ones, if a
      *> national alphabet is not known in a class condition,
      *> if the class of a national item is taken from its
      *> description, or its content is read as alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSNATL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NA FOR NATIONAL IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U PIC N(3) USAGE NATIONAL.
       01  X PIC X(3).
       01  GU GROUP-USAGE NATIONAL.
           05  UN PIC 9(3) USAGE NATIONAL.
       01  GS GROUP-USAGE NATIONAL.
           05  SN PIC S9(2) USAGE NATIONAL
               SIGN IS TRAILING SEPARATE CHARACTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N"ABC" TO U
           IF U IS ALPHABETIC DISPLAY "ITEM ABC T"
               ELSE DISPLAY "ITEM ABC F" END-IF
           MOVE N"A1C" TO U
           IF U IS ALPHABETIC DISPLAY "ITEM A1C T"
               ELSE DISPLAY "ITEM A1C F" END-IF
           MOVE "ABC" TO X
           IF FUNCTION NATIONAL-OF (X) IS ALPHABETIC
               DISPLAY "FUNCTION ABC T"
               ELSE DISPLAY "FUNCTION ABC F" END-IF
           MOVE "A1C" TO X
           IF FUNCTION NATIONAL-OF (X) IS ALPHABETIC
               DISPLAY "FUNCTION A1C T"
               ELSE DISPLAY "FUNCTION A1C F" END-IF
           MOVE N"123" TO GU
           IF UN IS NUMERIC DISPLAY "UN 123 T"
               ELSE DISPLAY "UN 123 F" END-IF
           MOVE N"1B3" TO GU
           IF UN IS NUMERIC DISPLAY "UN 1B3 T"
               ELSE DISPLAY "UN 1B3 F" END-IF
           MOVE N"12-" TO GU
           IF UN IS NUMERIC DISPLAY "UN 12- T"
               ELSE DISPLAY "UN 12- F" END-IF
           MOVE N"12-" TO GS
           IF SN IS NUMERIC DISPLAY "SN 12- T"
               ELSE DISPLAY "SN 12- F" END-IF
           MOVE N"123" TO GS
           IF SN IS NUMERIC DISPLAY "SN 123 T"
               ELSE DISPLAY "SN 123 F" END-IF
           MOVE N"A2-" TO GS
           IF SN IS NUMERIC DISPLAY "SN A2- T"
               ELSE DISPLAY "SN A2- F" END-IF
           MOVE N"101" TO U
           IF U IS BOOLEAN DISPLAY "ITEM 101 BOOLEAN T"
               ELSE DISPLAY "ITEM 101 BOOLEAN F" END-IF
           MOVE N"102" TO U
           IF U IS BOOLEAN DISPLAY "ITEM 102 BOOLEAN T"
               ELSE DISPLAY "ITEM 102 BOOLEAN F" END-IF
           MOVE N"ABC" TO U
           IF U IS NA DISPLAY "ITEM ABC NA T"
               ELSE DISPLAY "ITEM ABC NA F" END-IF
           STOP RUN.
