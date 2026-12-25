*>--- conformance-case
*> id: prototypes-of-one-name-with-other-parameters-control
*> rules: [2002-SR-8.4.5.4-p3]
*> accept: [2002]
*> source-format: free
*>---
*> The control of prototypes-of-one-name-with-other-parameters: the second prototype has another name. The
*> second interface declares a prototype SHOW as the first one does: the name is to be unique "within that
*> interface definition" (§2002:8.4.5.4) alone.
*> Fails if a compiler asks for unique names in all the interfaces of the compilation group.
IDENTIFICATION DIVISION.
PROGRAM-ID. IPDPARC.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "DONE"
    STOP RUN.
END PROGRAM IPDPARC.
IDENTIFICATION DIVISION.
INTERFACE-ID. IPDPARC1.
PROCEDURE DIVISION.
METHOD-ID. SHOW.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
PROCEDURE DIVISION USING P.
END METHOD SHOW.
METHOD-ID. SHOW-2.
DATA DIVISION.
LINKAGE SECTION.
01 Q PIC X(6).
PROCEDURE DIVISION USING Q.
END METHOD SHOW-2.
END INTERFACE IPDPARC1.
IDENTIFICATION DIVISION.
INTERFACE-ID. IPDPARC2.
PROCEDURE DIVISION.
METHOD-ID. SHOW.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
PROCEDURE DIVISION USING P.
END METHOD SHOW.
END INTERFACE IPDPARC2.
