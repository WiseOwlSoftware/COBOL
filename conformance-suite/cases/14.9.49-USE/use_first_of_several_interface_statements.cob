*>--- conformance-case
*> id: use_first_of_several_interface_statements
*> rules: [2002-GR-14.8.45.3-13, 2014-GR-14.9.45.3-13, GR-14.9.49.4-14]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.49.4 GR14 (§2014:14.9.45.3 GR13, §2002:14.8.45.3 GR13): the USE statements are analyzed "in the order
*> in which they are specified"; "b) If interface-name-1 is specified and the exception object that was raised is
*> described with an IMPLEMENTS clause that references interface-name-1, the associated declarative is executed and no
*> other declaratives are executed".
*> The USE statements name the interfaces UFSA, UFSC and UFSB, in this order. An object of UFSONE implements UFSB
*> alone: the two statements before it do not qualify. An object of UFSTWO implements UFSB and UFSC: both of their
*> statements qualify, and the first one written, that of UFSC, is executed alone.
*> A compiler that takes the first statement with an interface for every object with an IMPLEMENTS clause displays UFSA;
*> one that takes the last that qualifies, or follows the order of the IMPLEMENTS clause, displays UFSB for the second
*> object; one that executes each that qualifies displays both.
IDENTIFICATION DIVISION.
INTERFACE-ID. UFSA.
END INTERFACE UFSA.
IDENTIFICATION DIVISION.
INTERFACE-ID. UFSB.
END INTERFACE UFSB.
IDENTIFICATION DIVISION.
INTERFACE-ID. UFSC.
END INTERFACE UFSC.
IDENTIFICATION DIVISION.
CLASS-ID. UFSONE INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE UFSB.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS UFSB.
END OBJECT.
END CLASS UFSONE.
IDENTIFICATION DIVISION.
CLASS-ID. UFSTWO INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE UFSB
    INTERFACE UFSC.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS UFSB UFSC.
END OBJECT.
END CLASS UFSTWO.
IDENTIFICATION DIVISION.
PROGRAM-ID. UFSMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS UFSONE
    CLASS UFSTWO
    INTERFACE UFSA
    INTERFACE UFSB
    INTERFACE UFSC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION OBJECT UFSA.
D1-P.
    DISPLAY "  UFSA".
D2 SECTION.
    USE AFTER EXCEPTION OBJECT UFSC.
D2-P.
    DISPLAY "  UFSC".
D3 SECTION.
    USE AFTER EXCEPTION OBJECT UFSB.
D3-P.
    DISPLAY "  UFSB".
END DECLARATIVES.
M SECTION.
M-P.
    DISPLAY "OBJECT WITH UFSB"
    INVOKE UFSONE "NEW" RETURNING O
    RAISE O
    DISPLAY "OBJECT WITH UFSB AND UFSC"
    INVOKE UFSTWO "NEW" RETURNING O
    RAISE O
    DISPLAY "END"
    STOP RUN.
END PROGRAM UFSMAIN.
