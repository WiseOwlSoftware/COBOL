      *>--- conformance-case
      *> id: 2002-SR-11_6_2-5
      *> rules: [2002-SR-11.6.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR5 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR5
      *> permits GET PROPERTY cnt when cnt has no PROPERTY clause; the
      *> method returns cnt+1=43, so 043 is right, but DISPLAY res shows
      *> an unedited numeric item; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter INHERITS Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 cnt PIC 9(3) VALUE 42.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY cnt.
       DATA DIVISION.
       LINKAGE SECTION.
       01 val PIC 9(3).
       PROCEDURE DIVISION RETURNING val.
           COMPUTE val = cnt + 1
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter
           PROPERTY cnt.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 obj USAGE OBJECT REFERENCE Counter.
       01 res PIC 9(3).
       01 res-x PIC X(3).
       PROCEDURE DIVISION.
           INVOKE Counter "New" RETURNING obj
           MOVE cnt OF obj TO res
           MOVE res TO res-x
           DISPLAY res-x
           STOP RUN.
       END PROGRAM MAINP.
