      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1492-national-literal-fixed-continuation
      *> rules: [SR-6.3.5-1]
      *> portable: unverified
      *>---
      *> 6.3.5 2): 'National literals may be continued only with a
      *> floating literal continuation indicator.' This one is
      *> continued with the column-7 hyphen (kb/Work PB1492).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1492NAT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 X PIC N(80) VALUE N"ABCDE                                     
000600-    "FGH".
000700 PROCEDURE DIVISION.
000800 DISPLAY "X".
000900     STOP RUN.
      *>--- test
      *> id: pb3245-literal-not-continued-fixed
      *> rules: [SR-6.3.5-1, FMT-8.3.3.2.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3245 - ISO 6.3.5 1): continuation of a literal is
      *>   indicated when "A line terminates within an alphanumeric or
      *>   boolean literal without a closing delimiter and the next
      *>   line that is not a comment line or a blank line contains a
      *>   fixed continuation indicator". The literal below ends its
      *>   line open and the next line carries no indicator, so it is
      *>   never continued and never closed (8.3.3.2.2 prints the
      *>   closing quotation symbol). Refused at every edition, named
      *>   by COBOL5563 rather than by an unnamed parse error at the
      *>   opening delimiter (it was COBOL0001 "unexpected '"'").
      *>   cite.py --check 6.3.5 "A line terminates within an
      *>     alphanumeric or boolean literal without a closing
      *>     delimiter" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3245FX.
       PROCEDURE DIVISION.
           DISPLAY "NEVER CLOSED
           STOP RUN.
      *>--- test
      *> id: pb1492-pseudo-text-delimiter-split
      *> rules: [SR-6.3.5-2]
      *> portable: unverified
      *>---
      *> 6.3.5 2): 'All characters composing any multiple-character
      *> separator or multiple-character indicator shall be specified
      *> on the same line.' The opening pseudo-text delimiter == below
      *> is split across a continuation (kb/Work PB1492).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1492SPL.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 Q PIC X VALUE "Q".
000600 REPLACE =
000700-    =ABC== BY ==XYZ==.
000800 PROCEDURE DIVISION.
000900     DISPLAY Q.
001000     STOP RUN.
