      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-3-control
      *> rules: [2014-SR-12.3.7.2-3, SR-12.3.8.3-3, 2002-SR-12.2.7.2-3]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_3_7_2-3:
      *> the same program without the violation. IPLAINK, an interface
      *> definition without a USING clause, does specify the EXPANDS
      *> phrase: SR3 forbids it only with the clause.
       IDENTIFICATION DIVISION.
       CLASS-ID. ITEMK.
       END CLASS ITEMK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PIFK USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END INTERFACE PIFK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. POUTERK USING U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS U
           INTERFACE PIFK
           CLASS ITEMK.
       END INTERFACE POUTERK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IPLAINK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ITEMK
           INTERFACE PIFK
           INTERFACE IOUTK EXPANDS PIFK USING ITEMK.
       END INTERFACE IPLAINK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP1K.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINP1K.
