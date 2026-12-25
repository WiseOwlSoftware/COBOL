      *>--- conformance-case
      *> id: call_exception_phrases_without_on
      *> rules: [2002-FMT-14.8.4.1, 2014-FMT-14.9.4.1, FMT-14.9.4.2,
      *>    2002-SR-14.8.4.2-1, 2014-SR-14.9.4.2-1, SR-14.9.4.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.2 (§2014:14.9.4.1, §2002:14.8.4.1): in the phrases
      *> ON EXCEPTION and NOT ON EXCEPTION the word ON is optional, as
      *> BY is in BY REFERENCE and BY CONTENT. Each phrase is written
      *> here without it, once with NOT EXCEPTION first and once with
      *> EXCEPTION first.
      *> Lines 1 and 2 are the format with a literal or an identifier
      *> alone, lines 3 and 4 the format with a program-prototype-name:
      *> "identifier-1 AS program-prototype-name-1". Lines 1 and 3 call
      *> a program that is there: it shows its argument, and NOT
      *> EXCEPTION runs. Lines 2 and 4 name a program that is not there:
      *> EXCEPTION runs. Line 5 is the format with NESTED: the contained
      *> program moves "XXX" to its parameter, and A, passed with
      *> CONTENT alone, keeps its value.
      *> Fails if a phrase without ON is refused, or if the two phrases
      *> are bound by their order.
       PROGRAM-ID. K6ONWS IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
       END PROGRAM K6ONWS.
       PROGRAM-ID. K6ONWM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM K6ONWS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       01 W PIC X(12).
       01 NM PIC X(8) VALUE "K6ONWS".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "K6ONWS" USING REFERENCE A
               NOT EXCEPTION MOVE "1 CALLED" TO W
               EXCEPTION MOVE "1 NOT FOUND" TO W
           END-CALL
           DISPLAY W
           CALL "K6ONWN" USING CONTENT A
               EXCEPTION MOVE "2 NOT FOUND" TO W
               NOT EXCEPTION MOVE "2 CALLED" TO W
           END-CALL
           DISPLAY W
           CALL NM AS K6ONWS USING REFERENCE A
               EXCEPTION MOVE "3 NOT FOUND" TO W
               NOT EXCEPTION MOVE "3 CALLED" TO W
           END-CALL
           DISPLAY W
           MOVE "K6ONWN" TO NM
           CALL NM AS K6ONWS USING REFERENCE A
               NOT EXCEPTION MOVE "4 CALLED" TO W
               EXCEPTION MOVE "4 NOT FOUND" TO W
           END-CALL
           DISPLAY W
           CALL "K6ONWC" AS NESTED USING CONTENT A
           DISPLAY "5 " A
           STOP RUN.
       PROGRAM-ID. K6ONWC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "CONTAINED " L
           MOVE "XXX" TO L
           GOBACK.
       END PROGRAM K6ONWC.
       END PROGRAM K6ONWM.
       PROGRAM-ID. K6ONWS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "ARGUMENT " L
           GOBACK.
       END PROGRAM K6ONWS.
