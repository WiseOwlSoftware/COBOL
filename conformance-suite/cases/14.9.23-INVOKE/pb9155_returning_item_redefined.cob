*>--- conformance-case
*> id: pb9155_returning_item_redefined
*> rules: [SR-14.2.2-5, GR-14.9.23.4-8, 2014-SR-14.2.2-5,
*>     2014-GR-14.9.22.3-8, 2002-SR-14.1.2-5, 2002-GR-14.8.22.3-8]
*> accept: {from: 2002}
*> requires: [A.3-22]
*> source-format: free
*>---
*> kb/Work PB9155. A returning item may be redefined by a later entry of
*> the linkage section, and what is delivered is the item itself:
*>   §2002:14.1.2 SR5  "A data item defined subsequently in the linkage
*>     section may specify REDEFINES data-name-2"
*>   §2023:14.9.23.4 GR8  "If a RETURNING phrase is specified, the result
*>     of the activated method is placed into identifier-4"
*>   §2023:14.6.5  "the content of the data item referenced by that
*>     RETURNING phrase"
*> §2023:13.18.44.3 SR8 lets the redefinition of a level 01 item be of
*> another size, and each one here is larger or as large as the item.
*> A national, a boolean, a signed decimal and a floating-point item
*> are each returned by a factory method, an object method, a method
*> that overrides it, that method through an interface and through a
*> universal reference, an inline invocation, a function and a program.
*> A leg prints WRONG when the activator receives the storage behind
*> the item (its bytes, or more of them than the item has) in place of
*> the item's content, which is the value the element moved to it.
IDENTIFICATION DIVISION.
INTERFACE-ID. pb9155i.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. mn.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC N(3).
PROCEDURE DIVISION RETURNING r.
END METHOD mn.
IDENTIFICATION DIVISION.
METHOD-ID. mb.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC 1(8) USAGE BIT.
PROCEDURE DIVISION RETURNING r.
END METHOD mb.
IDENTIFICATION DIVISION.
METHOD-ID. md.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC S9(4)V99.
PROCEDURE DIVISION RETURNING r.
END METHOD md.
IDENTIFICATION DIVISION.
METHOD-ID. mf.
DATA DIVISION.
LINKAGE SECTION.
01 r USAGE FLOAT-LONG.
PROCEDURE DIVISION RETURNING r.
END METHOD mf.
END INTERFACE pb9155i.
IDENTIFICATION DIVISION.
CLASS-ID. pb9155k INHERITS BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE pb9155i.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. mn.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC N(3).
01 rq REDEFINES r PIC X(10).
PROCEDURE DIVISION RETURNING r.
    MOVE N"zyx" TO r.
END METHOD mn.
IDENTIFICATION DIVISION.
METHOD-ID. mb.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC 1(8) USAGE BIT.
01 rq REDEFINES r PIC X(2).
PROCEDURE DIVISION RETURNING r.
    MOVE B"00111100" TO r.
END METHOD mb.
IDENTIFICATION DIVISION.
METHOD-ID. md.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC S9(4)V99.
01 rq REDEFINES r PIC X(9).
PROCEDURE DIVISION RETURNING r.
    MOVE -1234.56 TO r.
END METHOD md.
IDENTIFICATION DIVISION.
METHOD-ID. mf.
DATA DIVISION.
LINKAGE SECTION.
01 r USAGE FLOAT-LONG.
01 rq REDEFINES r PIC X(40).
PROCEDURE DIVISION RETURNING r.
    MOVE -2.5 TO r.
END METHOD mf.
END FACTORY.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS pb9155i.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. mn.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC N(3).
01 rq REDEFINES r PIC X(10).
PROCEDURE DIVISION RETURNING r.
    MOVE N"zyx" TO r.
END METHOD mn.
IDENTIFICATION DIVISION.
METHOD-ID. mb.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC 1(8) USAGE BIT.
01 rq REDEFINES r PIC X(2).
PROCEDURE DIVISION RETURNING r.
    MOVE B"00111100" TO r.
END METHOD mb.
IDENTIFICATION DIVISION.
METHOD-ID. md.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC S9(4)V99.
01 rq REDEFINES r PIC X(9).
PROCEDURE DIVISION RETURNING r.
    MOVE -1234.56 TO r.
END METHOD md.
IDENTIFICATION DIVISION.
METHOD-ID. mf.
DATA DIVISION.
LINKAGE SECTION.
01 r USAGE FLOAT-LONG.
01 rq REDEFINES r PIC X(40).
PROCEDURE DIVISION RETURNING r.
    MOVE -2.5 TO r.
END METHOD mf.
END OBJECT.
END CLASS pb9155k.
IDENTIFICATION DIVISION.
CLASS-ID. pb9155s INHERITS pb9155k.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS pb9155k.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. mn OVERRIDE.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC N(3).
01 rq REDEFINES r PIC X(10).
PROCEDURE DIVISION RETURNING r.
    MOVE N"zyx" TO r.
END METHOD mn.
IDENTIFICATION DIVISION.
METHOD-ID. mb OVERRIDE.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC 1(8) USAGE BIT.
01 rq REDEFINES r PIC X(2).
PROCEDURE DIVISION RETURNING r.
    MOVE B"00111100" TO r.
END METHOD mb.
IDENTIFICATION DIVISION.
METHOD-ID. md OVERRIDE.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC S9(4)V99.
01 rq REDEFINES r PIC X(9).
PROCEDURE DIVISION RETURNING r.
    MOVE -1234.56 TO r.
END METHOD md.
IDENTIFICATION DIVISION.
METHOD-ID. mf OVERRIDE.
DATA DIVISION.
LINKAGE SECTION.
01 r USAGE FLOAT-LONG.
01 rq REDEFINES r PIC X(40).
PROCEDURE DIVISION RETURNING r.
    MOVE -2.5 TO r.
END METHOD mf.
END OBJECT.
END CLASS pb9155s.
IDENTIFICATION DIVISION.
FUNCTION-ID. pb9155fn.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC N(3).
01 rq REDEFINES r PIC X(10).
PROCEDURE DIVISION RETURNING r.
    MOVE N"zyx" TO r.
END FUNCTION pb9155fn.
IDENTIFICATION DIVISION.
FUNCTION-ID. pb9155fb.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC 1(8) USAGE BIT.
01 rq REDEFINES r PIC X(2).
PROCEDURE DIVISION RETURNING r.
    MOVE B"00111100" TO r.
END FUNCTION pb9155fb.
IDENTIFICATION DIVISION.
FUNCTION-ID. pb9155fd.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC S9(4)V99.
01 rq REDEFINES r PIC X(9).
PROCEDURE DIVISION RETURNING r.
    MOVE -1234.56 TO r.
END FUNCTION pb9155fd.
IDENTIFICATION DIVISION.
FUNCTION-ID. pb9155ff.
DATA DIVISION.
LINKAGE SECTION.
01 r USAGE FLOAT-LONG.
01 rq REDEFINES r PIC X(40).
PROCEDURE DIVISION RETURNING r.
    MOVE -2.5 TO r.
END FUNCTION pb9155ff.
IDENTIFICATION DIVISION.
PROGRAM-ID. pb9155m.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS pb9155k
    CLASS pb9155s
    INTERFACE pb9155i
    FUNCTION pb9155fn
    FUNCTION pb9155fb
    FUNCTION pb9155fd
    FUNCTION pb9155ff.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ok USAGE OBJECT REFERENCE pb9155k.
01 oi USAGE OBJECT REFERENCE pb9155i.
01 ou USAGE OBJECT REFERENCE.
01 wn PIC N(3).
01 en PIC N(3).
01 wb PIC 1(8) USAGE BIT.
01 eb PIC 1(8) USAGE BIT.
01 wd PIC S9(4)V99.
01 ed PIC S9(4)V99.
01 wf USAGE FLOAT-LONG.
01 ef USAGE FLOAT-LONG.
PROCEDURE DIVISION.
    MOVE N"zyx" TO en
    MOVE B"00111100" TO eb
    MOVE -1234.56 TO ed
    MOVE -2.5 TO ef
    INITIALIZE wn
    INVOKE pb9155k "mn" RETURNING wn
    IF wn = en DISPLAY "factory method, national: right"
        ELSE DISPLAY "factory method, national: WRONG" END-IF
    INITIALIZE wb
    INVOKE pb9155k "mb" RETURNING wb
    IF wb = eb DISPLAY "factory method, boolean: right"
        ELSE DISPLAY "factory method, boolean: WRONG" END-IF
    INITIALIZE wd
    INVOKE pb9155k "md" RETURNING wd
    IF wd = ed DISPLAY "factory method, decimal: right"
        ELSE DISPLAY "factory method, decimal: WRONG" END-IF
    INITIALIZE wf
    INVOKE pb9155k "mf" RETURNING wf
    IF wf = ef DISPLAY "factory method, float: right"
        ELSE DISPLAY "factory method, float: WRONG" END-IF
    INVOKE pb9155k "NEW" RETURNING ok
    INITIALIZE wn
    INVOKE ok "mn" RETURNING wn
    IF wn = en DISPLAY "object method, national: right"
        ELSE DISPLAY "object method, national: WRONG" END-IF
    INITIALIZE wb
    INVOKE ok "mb" RETURNING wb
    IF wb = eb DISPLAY "object method, boolean: right"
        ELSE DISPLAY "object method, boolean: WRONG" END-IF
    INITIALIZE wd
    INVOKE ok "md" RETURNING wd
    IF wd = ed DISPLAY "object method, decimal: right"
        ELSE DISPLAY "object method, decimal: WRONG" END-IF
    INITIALIZE wf
    INVOKE ok "mf" RETURNING wf
    IF wf = ef DISPLAY "object method, float: right"
        ELSE DISPLAY "object method, float: WRONG" END-IF
    INVOKE pb9155s "NEW" RETURNING ok
    SET oi TO ok
    SET ou TO ok
    INITIALIZE wn
    INVOKE ok "mn" RETURNING wn
    IF wn = en DISPLAY "overriding method, national: right"
        ELSE DISPLAY "overriding method, national: WRONG" END-IF
    INITIALIZE wb
    INVOKE ok "mb" RETURNING wb
    IF wb = eb DISPLAY "overriding method, boolean: right"
        ELSE DISPLAY "overriding method, boolean: WRONG" END-IF
    INITIALIZE wd
    INVOKE ok "md" RETURNING wd
    IF wd = ed DISPLAY "overriding method, decimal: right"
        ELSE DISPLAY "overriding method, decimal: WRONG" END-IF
    INITIALIZE wf
    INVOKE ok "mf" RETURNING wf
    IF wf = ef DISPLAY "overriding method, float: right"
        ELSE DISPLAY "overriding method, float: WRONG" END-IF
    INITIALIZE wn
    INVOKE oi "mn" RETURNING wn
    IF wn = en DISPLAY "interface, national: right"
        ELSE DISPLAY "interface, national: WRONG" END-IF
    INITIALIZE wb
    INVOKE oi "mb" RETURNING wb
    IF wb = eb DISPLAY "interface, boolean: right"
        ELSE DISPLAY "interface, boolean: WRONG" END-IF
    INITIALIZE wd
    INVOKE oi "md" RETURNING wd
    IF wd = ed DISPLAY "interface, decimal: right"
        ELSE DISPLAY "interface, decimal: WRONG" END-IF
    INITIALIZE wf
    INVOKE oi "mf" RETURNING wf
    IF wf = ef DISPLAY "interface, float: right"
        ELSE DISPLAY "interface, float: WRONG" END-IF
    INITIALIZE wn
    INVOKE ou "mn" RETURNING wn
    IF wn = en DISPLAY "universal reference, national: right"
        ELSE DISPLAY "universal reference, national: WRONG" END-IF
    INITIALIZE wb
    INVOKE ou "mb" RETURNING wb
    IF wb = eb DISPLAY "universal reference, boolean: right"
        ELSE DISPLAY "universal reference, boolean: WRONG" END-IF
    INITIALIZE wd
    INVOKE ou "md" RETURNING wd
    IF wd = ed DISPLAY "universal reference, decimal: right"
        ELSE DISPLAY "universal reference, decimal: WRONG" END-IF
    INITIALIZE wf
    INVOKE ou "mf" RETURNING wf
    IF wf = ef DISPLAY "universal reference, float: right"
        ELSE DISPLAY "universal reference, float: WRONG" END-IF
    INITIALIZE wn
    MOVE pb9155k :: "mn" TO wn
    IF wn = en DISPLAY "inline invocation, national: right"
        ELSE DISPLAY "inline invocation, national: WRONG" END-IF
    INITIALIZE wb
    MOVE pb9155k :: "mb" TO wb
    IF wb = eb DISPLAY "inline invocation, boolean: right"
        ELSE DISPLAY "inline invocation, boolean: WRONG" END-IF
    INITIALIZE wd
    MOVE pb9155k :: "md" TO wd
    IF wd = ed DISPLAY "inline invocation, decimal: right"
        ELSE DISPLAY "inline invocation, decimal: WRONG" END-IF
    INITIALIZE wf
    MOVE pb9155k :: "mf" TO wf
    IF wf = ef DISPLAY "inline invocation, float: right"
        ELSE DISPLAY "inline invocation, float: WRONG" END-IF
    INITIALIZE wn
    MOVE FUNCTION pb9155fn TO wn
    IF wn = en DISPLAY "function, national: right"
        ELSE DISPLAY "function, national: WRONG" END-IF
    INITIALIZE wb
    MOVE FUNCTION pb9155fb TO wb
    IF wb = eb DISPLAY "function, boolean: right"
        ELSE DISPLAY "function, boolean: WRONG" END-IF
    INITIALIZE wd
    MOVE FUNCTION pb9155fd TO wd
    IF wd = ed DISPLAY "function, decimal: right"
        ELSE DISPLAY "function, decimal: WRONG" END-IF
    INITIALIZE wf
    MOVE FUNCTION pb9155ff TO wf
    IF wf = ef DISPLAY "function, float: right"
        ELSE DISPLAY "function, float: WRONG" END-IF
    INITIALIZE wn
    CALL "pb9155pn" RETURNING wn
    IF wn = en DISPLAY "program, national: right"
        ELSE DISPLAY "program, national: WRONG" END-IF
    INITIALIZE wb
    CALL "pb9155pb" RETURNING wb
    IF wb = eb DISPLAY "program, boolean: right"
        ELSE DISPLAY "program, boolean: WRONG" END-IF
    INITIALIZE wd
    CALL "pb9155pd" RETURNING wd
    IF wd = ed DISPLAY "program, decimal: right"
        ELSE DISPLAY "program, decimal: WRONG" END-IF
    INITIALIZE wf
    CALL "pb9155pf" RETURNING wf
    IF wf = ef DISPLAY "program, float: right"
        ELSE DISPLAY "program, float: WRONG" END-IF
    STOP RUN.
END PROGRAM pb9155m.
IDENTIFICATION DIVISION.
PROGRAM-ID. pb9155pn.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC N(3).
01 rq REDEFINES r PIC X(10).
PROCEDURE DIVISION RETURNING r.
    MOVE N"zyx" TO r.
END PROGRAM pb9155pn.
IDENTIFICATION DIVISION.
PROGRAM-ID. pb9155pb.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC 1(8) USAGE BIT.
01 rq REDEFINES r PIC X(2).
PROCEDURE DIVISION RETURNING r.
    MOVE B"00111100" TO r.
END PROGRAM pb9155pb.
IDENTIFICATION DIVISION.
PROGRAM-ID. pb9155pd.
DATA DIVISION.
LINKAGE SECTION.
01 r PIC S9(4)V99.
01 rq REDEFINES r PIC X(9).
PROCEDURE DIVISION RETURNING r.
    MOVE -1234.56 TO r.
END PROGRAM pb9155pd.
IDENTIFICATION DIVISION.
PROGRAM-ID. pb9155pf.
DATA DIVISION.
LINKAGE SECTION.
01 r USAGE FLOAT-LONG.
01 rq REDEFINES r PIC X(40).
PROCEDURE DIVISION RETURNING r.
    MOVE -2.5 TO r.
END PROGRAM pb9155pf.
