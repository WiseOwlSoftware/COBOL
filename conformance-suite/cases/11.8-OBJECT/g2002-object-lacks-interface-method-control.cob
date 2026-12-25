*>--- conformance-case
*> id: g2002-object-lacks-interface-method-control
*> rules: [SR-11.8.3-2, 2014-SR-11.8.2-2, 2002-SR-11.7.2-2,
*>    2014-GR-9.3.8.1.2-p1, GR-9.3.8.2.3-1, 2014-GR-9.3.8.1.2-1,
*>    2002-GR-9.3.7.1.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of g2002-object-lacks-interface-method:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IBVN7BK.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4).
       PROCEDURE DIVISION USING BY VALUE A.
       END METHOD M.
       END INTERFACE IBVN7BK.
       IDENTIFICATION DIVISION.
       CLASS-ID. CBVN7BK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IBVN7BK.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IBVN7BK.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4).
       PROCEDURE DIVISION USING BY VALUE A.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS CBVN7BK.
IDENTIFICATION DIVISION.
PROGRAM-ID. CBVN7MBK.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM CBVN7MBK.
