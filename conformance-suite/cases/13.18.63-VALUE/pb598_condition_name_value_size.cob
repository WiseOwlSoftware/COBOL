      *>--- conformance-case
      *> id: pb598_condition_name_value_size
      *> rules: [SR-13.18.63.3-4, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR4 (§2014:13.18.63.2 SR4, §2002:13.16.61.2
      *> SR4): "Alphanumeric literals in the VALUE clause of an
      *> elementary item shall not exceed the size indicated by an
      *> explicit PICTURE clause." A condition-name is no elementary
      *> item and has no PICTURE clause of its own, so its literal may
      *> be longer than the conditional variable. (§1985:VI.5.15.3 SR3
      *> speaks of "an item"; at 85 the literals are refused.)
      *> Fails if a condition-name is held to the size of its
      *> conditional variable.
      *> The comparison follows the rules for relation conditions: the
      *> shorter operand is extended with spaces on the right. SET to
      *> TRUE aligns the literal at the left and truncates it on the
      *> right.
      *> T1  XV "c", XC "cd": different at position 2: FALSE.
      *> T2  SET XC TO TRUE leaves "c", and XC is still FALSE.
      *> T3  XV "c", range "aa" THRU "zz" in the sequence STANDARD-1:
      *>     "c " is inside: TRUE.
      *> T4  XV "A": an uppercase letter comes before "a": FALSE.
      *> T5  YV "de" is equal to the second literal: TRUE.
      *> T6  YV "ab" is equal to neither "abc" nor "de": FALSE.
      *> T7  SET YC TO TRUE takes the first literal, cut to "ab"; YC is
      *>     FALSE then.
      *> T8  A literal of the size of the item: TRUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB598P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET SEVEN-BIT IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XV PIC X.
          88 XC VALUE "cd".
          88 XR VALUE "aa" THRU "zz" IN SEVEN-BIT.
       01 YV PIC X(2).
          88 YC VALUE "abc" "de".
       01 ZV PIC X(2).
          88 ZC VALUE "cd".
       PROCEDURE DIVISION.
       MAIN.
           MOVE "c" TO XV
           IF XC DISPLAY "T1=TRUE" ELSE DISPLAY "T1=FALSE" END-IF
           SET XC TO TRUE
           DISPLAY "T2=[" XV "]"
           IF XC DISPLAY "T2B=TRUE" ELSE DISPLAY "T2B=FALSE" END-IF
           MOVE "c" TO XV
           IF XR DISPLAY "T3=TRUE" ELSE DISPLAY "T3=FALSE" END-IF
           MOVE "A" TO XV
           IF XR DISPLAY "T4=TRUE" ELSE DISPLAY "T4=FALSE" END-IF
           MOVE "de" TO YV
           IF YC DISPLAY "T5=TRUE" ELSE DISPLAY "T5=FALSE" END-IF
           MOVE "ab" TO YV
           IF YC DISPLAY "T6=TRUE" ELSE DISPLAY "T6=FALSE" END-IF
           SET YC TO TRUE
           DISPLAY "T7=[" YV "]"
           IF YC DISPLAY "T7B=TRUE" ELSE DISPLAY "T7B=FALSE" END-IF
           MOVE "cd" TO ZV
           IF ZC DISPLAY "T8=TRUE" ELSE DISPLAY "T8=FALSE" END-IF
           STOP RUN.
