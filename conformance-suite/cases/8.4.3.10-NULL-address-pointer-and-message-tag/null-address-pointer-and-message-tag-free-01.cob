*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb452_function_address_runtime
*> rules: [GR-8.4.3.10.4-2, SR-8.4.3.12.3-1, SR-8.4.3.12.3-3, GR-8.4.3.12.4-1, GR-8.4.3.12.4-2, GR-8.4.3.12.4-4, GR-14.9.39.4-14, GR-14.9.39.4-15, DOC-A.1-125, DOC-A.1-174, DOC-A.1-210]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO/IEC 1989:2023 §2023:8.4.3.12.4 GR1a — the ADDRESS OF FUNCTION *identifier-1* form, whose operand's
      *> CONTENT names the function at RUN time — with both run-time screens the compile-time SR20 compare
      *> cannot reach. kb/Work PB452.
      *>
      *> §2023:8.4.3.12.3 SR1 — "Identifier-1 shall be of category alphanumeric or national"; WS-NAME is PIC X.
      *> §2023:8.4.3.12.4 GR4 — "If the runtime system cannot locate the function, the EC-FUNCTION-NOT-FOUND
      *>   exception condition is set to exist and the value of the address-identifier is the predefined
      *>   address NULL."  The VALUE is defined, so the store still happens.
      *> §2023:14.9.39.4 GR14 — "If the address identified by identifier-13 is neither the predefined address NULL
      *>   nor the address of a function defined with the same signature …, the EC-FUNCTION-PTR-INVALID
      *>   exception condition is set to exist, NO DATA ITEMS ARE CHANGED, and the execution of the SET
      *>   statement is terminated."  The outcome is NAMED, so the store is skipped whether or not the
      *>   condition is being checked; only the raise is checking-gated (§2023:14.6.13.1.4).
      *> §2023:14.6.13.1.3 GR5 — both conditions are FATAL (Table 13): "If execution of the declarative completes
      *>   normally the execution of the run unit is terminated abnormally". >>TURN … CHECKING ON enables
      *>   them so their declaratives run, and each declarative ends with RESUME AT NEXT STATEMENT
      *>   (§2023:14.9.33.4 GR2; NOTE 2 of 5)) so the program continues past the SET (kb/Work PB1549).
      *>
      *> EXPECTED OUTPUT, derived line by line:
      *>   A-SET      WS-NAME holds "PBRTDBL", the function IS locatable, so FPD holds its address (GR1a/GR2).
      *>   NF-RAISED  WS-NAME holds "NOSUCHFN": GR4 sets EC-FUNCTION-NOT-FOUND, whose declarative runs …
      *>   B-NULL     … and the address-identifier's value is the predefined address NULL, which IS stored.
      *>   PI-RAISED  FPD is re-set to PBRTDBL (1 formal), then to PBRTZERO (0 formals). FPD is restricted to
      *>              PBRTDBL, so GR14's signature test fails and EC-FUNCTION-PTR-INVALID's declarative runs …
      *>   C-KEPT     … and NO DATA ITEM IS CHANGED: FPD still holds PBRTDBL's address, so it equals FPREF.
      *>              (Neither NULL — which would be the GR4 outcome — nor PBRTZERO's address.)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBRTDBL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ARG PIC S9(4).
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
           COMPUTE L-RES = L-ARG * 2
           GOBACK.
       END FUNCTION PBRTDBL.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBRTZERO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 0 TO L-RES
           GOBACK.
       END FUNCTION PBRTZERO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB452FA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PBRTDBL
           FUNCTION PBRTZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FPD USAGE FUNCTION-POINTER TO PBRTDBL.
       01 FPREF USAGE FUNCTION-POINTER TO PBRTDBL.
       01 WS-NAME PIC X(12).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-NF SECTION.
           USE AFTER EXCEPTION CONDITION EC-FUNCTION-NOT-FOUND.
       D-NF-P.
           DISPLAY "NF-RAISED"
           RESUME AT NEXT STATEMENT.
       D-PI SECTION.
           USE AFTER EXCEPTION CONDITION EC-FUNCTION-PTR-INVALID.
       D-PI-P.
           DISPLAY "PI-RAISED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           >>TURN EC-FUNCTION-NOT-FOUND EC-FUNCTION-PTR-INVALID CHECKING ON
           SET FPREF TO ADDRESS OF FUNCTION PBRTDBL
           MOVE "PBRTDBL" TO WS-NAME
           SET FPD TO ADDRESS OF FUNCTION WS-NAME
           IF FPD = FPREF
               DISPLAY "A-SET"
           ELSE
               DISPLAY "A-NOTSET"
           END-IF
           MOVE "NOSUCHFN" TO WS-NAME
           SET FPD TO ADDRESS OF FUNCTION WS-NAME
           IF FPD = NULL
               DISPLAY "B-NULL"
           ELSE
               DISPLAY "B-NOTNULL"
           END-IF
           MOVE "PBRTDBL" TO WS-NAME
           SET FPD TO ADDRESS OF FUNCTION WS-NAME
           MOVE "PBRTZERO" TO WS-NAME
           SET FPD TO ADDRESS OF FUNCTION WS-NAME
           IF FPD = FPREF
               DISPLAY "C-KEPT"
           ELSE
               DISPLAY "C-CHANGED"
           END-IF
           STOP RUN.
       END PROGRAM PB452FA.
*>--- test
*> id: pb452_set_function_pointer
*> rules: [GR-8.4.3.10.4-2, SR-8.4.3.12.3-2, SR-8.4.3.12.3-3, GR-8.4.3.12.4-1, GR-8.4.3.12.4-2, GR-8.4.3.12.4-3, GR-13.18.60.4-26, SR-14.9.39.3-20, GR-14.9.39.4-14, GR-14.9.39.4-15, DOC-A.1-174, DOC-A.1-210]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:14.9.39.2 Format 8 (function-pointer-assignment) end to end, at the edition the
      *> category was introduced. kb/Work PB452 + PB817.
      *>
      *> §2023:13.18.60.4 GR26 — "A data description entry that specifies the USAGE FUNCTION-POINTER clause
      *> specifies a function-pointer data item … that may contain the address of a function"; the TO phrase is
      *> unbracketed in the printed general format (folio 503), so FP1/FP2 are restricted to PBF8DBL.
      *> §2023:8.4.3.12.4 GR1b / GR2 — ADDRESS OF FUNCTION function-prototype-name-1 yields the address of the
      *> function identified by the externalized function-name in its FUNCTION-ID paragraph.
      *> §2023:14.9.39.4 GR14 — "The address identified by identifier-13 is stored in each data item referenced by
      *> identifier-12 in the order specified."
      *> §2023:8.8.4.2.16 — two function-pointers are equal when they identify the same function, or are both NULL.
      *> §2023:8.4.3.10.4 GR2 — the predefined address NULL is guaranteed not to be any function's address.
      *>
      *> EXPECTED OUTPUT, derived line by line:
      *>   BOTH-SET   FP1 and FP2 both hold PBF8DBL's address after the two receivers are set in one statement
      *>              (GR14's "each data item referenced by identifier-12"), so neither equals NULL.
      *>   SAME       FP3 took FP1's address through the plain Format-8 carrier copy, so FP3 = FP1 (§2023:8.8.4.2.16).
      *>   NULL1      SET FP1 TO NULL stores the predefined NULL function address in FP1 only …
      *>   NOTNULL3   … and leaves FP3, an independent item, holding the address (GR14 changes only identifier-12).
      *>   OF-OPTIONAL  `SET FP2 TO ADDRESS FUNCTION PBF8DBL` — OF is NOT underlined in the printed
      *>              §2023:8.4.3.12.2 figure (folio 141), so §2023:8.3.2.4.3 makes the OF-less spelling conforming and it
      *>              must produce the very same address: FP2 = FP3 again.
      *>
      *> BEFORE/AFTER 000000042 IS THE ANNEX A.1 ITEM 174 WITNESS (docs/CONFORMANCE.md §7 row DOC-A.1-174).
      *> §2023:14.9.39.4 GR15 makes "the effect of the SET statement on the function whose address is being stored
      *> in the function-pointer" implementor-defined, and this implementation's determination is NONE: the
      *> function is neither activated nor initialized nor otherwise disturbed. Activating PBF8DBL(21) before
      *> the first SET and after the last one must therefore print the identical 000000042 both times.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBF8DBL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ARG PIC S9(4).
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
           COMPUTE L-RES = L-ARG * 2
           GOBACK.
       END FUNCTION PBF8DBL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB452F8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PBF8DBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP1 USAGE FUNCTION-POINTER TO PBF8DBL.
       01 FP2 USAGE FUNCTION-POINTER TO PBF8DBL.
       01 FP3 USAGE FUNCTION-POINTER TO PBF8DBL.
       01 WS-R PIC 9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE WS-R = FUNCTION PBF8DBL(21)
           DISPLAY "BEFORE " WS-R
           SET FP1 FP2 TO ADDRESS OF FUNCTION PBF8DBL
           IF FP1 NOT = NULL AND FP2 NOT = NULL
               DISPLAY "BOTH-SET"
           ELSE
               DISPLAY "NOT-BOTH-SET"
           END-IF
           SET FP3 TO FP1
           IF FP3 = FP1
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFF"
           END-IF
           SET FP1 TO NULL
           IF FP1 = NULL
               DISPLAY "NULL1"
           ELSE
               DISPLAY "NOTNULL1"
           END-IF
           IF FP3 = NULL
               DISPLAY "NULL3"
           ELSE
               DISPLAY "NOTNULL3"
           END-IF
           SET FP2 TO ADDRESS FUNCTION PBF8DBL
           IF FP2 = FP3
               DISPLAY "OF-OPTIONAL"
           ELSE
               DISPLAY "OF-REJECTED"
           END-IF
           COMPUTE WS-R = FUNCTION PBF8DBL(21)
           DISPLAY "AFTER " WS-R
           GOBACK.
       END PROGRAM PB452F8.
*>--- test
*> id: pb148-display-null
*> rules: [SR-8.4.3.10.3-1]
*> portable: unverified
*>---
      *> NULL is NOT a figurative constant (8.3.3.6.2 lists Formats 1-7
      *> only); it is the predefined object reference / address
      *> (8.4.3.7 / 8.4.3.10) - class pointer, which 14.9.11.3 SR1
      *> excludes. It previously printed U+0000 (kb/Work PB148). The refusal
      *> is the one 8.4.3.10.3 SR1 context screen, COBOL2576 (kb/Work PB1427).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB148N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY NULL
           STOP RUN.
*>--- test
*> id: pb216-status-null
*> rules: [SR-8.4.3.10.3-1]
*> portable: unverified
*>---
      *> ISO 14.9.42.2 writes the STOP RUN status slot { identifier-1 |
      *> literal-1 }. NULL is neither: 8.3.3.6.2 lists no NULL format among the
      *> seven figurative constants, and 8.4.3.10.1 makes it "a predefined
      *> address of class pointer or a predefined content of class message-tag",
      *> whose 8.4.3.10.3 SR1 admits it "only as a sending operand in an
      *> INITIALIZE or a SET statement; as an argument in a program-prototype
      *> format CALL statement, a function-prototype format function activation,
      *> or a method invocation; or in a pointer-or-object-reference relation
      *> condition". The termination-status phrase is none of those.
      *> It once parsed as a figurative constant and reached the GR5 renderer
      *> (kb/Work PB216); NULL is now its own identifier rule, refused here by
      *> the one 8.4.3.10.3 SR1 context screen, COBOL2576 (kb/Work PB1427).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB216N1.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN WITH ERROR STATUS NULL.
