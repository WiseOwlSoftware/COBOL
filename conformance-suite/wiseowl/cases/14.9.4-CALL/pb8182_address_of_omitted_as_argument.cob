      *>--- conformance-case
      *> id: pb8182_address_of_omitted_as_argument
      *> rules: [GR-14.9.4.4-12, 2014-GR-14.9.4.3-12, 2002-GR-14.8.4.3-12,
      *>    2014-GR-14.6.12.1.5-T14.72]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> PB8182 - D-OMITTED-ADDRESS (docs/conformance/3): the argument here
      *> is the data-address-identifier, whose "unique data item" (8.4.3.11.4
      *> GR1) is what is passed; G is not the argument but identifier-1 of
      *> it, so the reference to G raises the condition. G written as the
      *> argument itself is the exception of 14.9.4.4 GR12, and the
      *> parameter it corresponds to is omitted in its turn.
       >>TURN EC-PROGRAM-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8182A.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           CALL "PB8182B" AS NESTED USING OMITTED.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8182B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G PIC X(3).
       PROCEDURE DIVISION USING OPTIONAL G.
       DECLARATIVES.
       H0 SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-ARG-OMITTED.
       H0P.
           DISPLAY "   RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "ADDRESS OF G AS THE ARGUMENT".
           CALL "PB8182D" AS NESTED USING ADDRESS OF G.
           DISPLAY "G AS THE ARGUMENT".
           CALL "PB8182E" AS NESTED USING G.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8182D.
       DATA DIVISION.
       LINKAGE SECTION.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION USING Q.
           DISPLAY "   ACTIVATED".
           GOBACK.
       END PROGRAM PB8182D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8182E.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F PIC X(3).
       PROCEDURE DIVISION USING OPTIONAL F.
           IF F IS OMITTED DISPLAY "   OMITTED IN ITS TURN".
           GOBACK.
       END PROGRAM PB8182E.
       END PROGRAM PB8182B.
       END PROGRAM PB8182A.
