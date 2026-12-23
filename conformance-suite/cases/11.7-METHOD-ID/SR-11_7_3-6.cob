      *>--- conformance-case
      *> id: SR-11_7_3-6
      *> rules: [SR-11.7.3-6, 2014-SR-11.7.2-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.7.3 SR6 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:11.7.3 SR6) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter INHERITS FROM Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       FACTORY.
       END FACTORY.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 cnt PIC 9(3) VALUE 42.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY Amount.
       DATA DIVISION.
       LINKAGE SECTION.
       01 res PIC 9(3).
       PROCEDURE DIVISION RETURNING res.
           COMPUTE res = cnt + 1
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Main.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter
           PROPERTY Amount.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 obj USAGE OBJECT REFERENCE Counter.
       01 val PIC 9(3).
       01  VAL-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE Counter "New" RETURNING obj
           MOVE Amount OF obj TO val
           MOVE VAL TO VAL-E
           DISPLAY VAL-E
           STOP RUN.
       END PROGRAM Main.
