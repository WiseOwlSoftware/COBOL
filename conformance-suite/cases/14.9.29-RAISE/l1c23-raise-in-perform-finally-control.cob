*>--- conformance-case
*> id: l1c23-raise-in-perform-finally-control
*> rules: [SR-14.9.29.3-4]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of
*> l1c23-raise-in-perform-finally:
*> the same program with the violation removed.
       >>TURN EC-SIZE-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C23L-C.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM
               DISPLAY "IMP-1"
           WHEN EC-SIZE-OVERFLOW
               DISPLAY "HANDLER"
           FINALLY
               DISPLAY "F"
           END-PERFORM
           STOP RUN.
