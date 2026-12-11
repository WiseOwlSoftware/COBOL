      *>--- conformance-case
      *> id: w85_1985-SR-VI_6_22_3-1
      *> rules: [1985-SR-VI.6.22.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.22.3 SR1 (THE SEARCH STATEMENT): "In both
      *>   formats 1 and 2, identifier-1 must not be
      *>   subscripted or reference modified, but its
      *>   description must contain an OCCURS clause including
      *>   an INDEXED BY phrase." The legal form: identifier-1
      *>   is the table element ENT, written without a
      *>   subscript, whose OCCURS clause names INDEXED BY IX;
      *>   "The description of identifier-1 in format 2 must
      *>   also contain the KEY IS phrase in its OCCURS
      *>   clause." ENT carries ASCENDING KEY IS ENT-K, so
      *>   both SEARCH (format 1) and SEARCH ALL (format 2)
      *>   are legal.
      *> Derivation: the table holds the keys 1 2 3 with the
      *>   values A B C. The key 2 is the second element, so
      *>   the serial and the binary search both find it and
      *>   display the value B. The key 7 is in no element:
      *>   the serial search steps on ("If none of the
      *>   conditions is satisfied, the index-name for
      *>   identifier-1 is incremented to obtain reference to
      *>   the next occurrence." §1985:VI.6.22.4 GR2b) past
      *>   the last element, and the binary search finds none
      *>   ("control is passed to imperative-statement-1 of
      *>   the AT END phrase, when specified" §1985:VI.6.22.4
      *>   GR4), so the AT END phrase of each search is
      *>   executed. The keys are numeric, so no collating
      *>   sequence is read.
      *> How it can fail: a compiler that rejects the
      *>   unsubscripted subject, or searches the wrong
      *>   element or reaches no end.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SEARCH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RAW.
           05  FILLER PIC X(6) VALUE "1A2B3C".
       01  TBL REDEFINES RAW.
           05  ENT OCCURS 3 TIMES ASCENDING KEY IS ENT-K
                   INDEXED BY IX.
               10  ENT-K PIC 9.
               10  ENT-V PIC X.
       01  WANT  PIC 9 VALUE 2.
       01  MISS  PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 1.
           SEARCH ENT
               AT END DISPLAY "SERIAL NOT FOUND"
               WHEN ENT-K (IX) = WANT DISPLAY "SERIAL " ENT-V (IX)
           END-SEARCH.
           SEARCH ALL ENT
               AT END DISPLAY "BINARY NOT FOUND"
               WHEN ENT-K (IX) = WANT DISPLAY "BINARY " ENT-V (IX)
           END-SEARCH.
           SET IX TO 1.
           SEARCH ENT
               AT END DISPLAY "SERIAL NOT FOUND"
               WHEN ENT-K (IX) = MISS DISPLAY "SERIAL " ENT-V (IX)
           END-SEARCH.
           SEARCH ALL ENT
               AT END DISPLAY "BINARY NOT FOUND"
               WHEN ENT-K (IX) = MISS DISPLAY "BINARY " ENT-V (IX)
           END-SEARCH.
           STOP RUN.
