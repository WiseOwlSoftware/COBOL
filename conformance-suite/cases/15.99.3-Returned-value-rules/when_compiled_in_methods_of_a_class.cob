      *>--- conformance-case
      *> id: when_compiled_in_methods_of_a_class
      *> rules: [RV-15.99.3-2, 2014-RV-15.92.2-2, 2002-RV-15.80.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.99.3 RV2 (§2014:15.92.2 RV2, §2002:15.80.2 RV2): "The
      *> returned value in a contained source unit is the compilation
      *> date and time associated with the compilation unit in which it
      *> is contained." The class definition is the compilation unit; a
      *> method of its factory definition and one of its object
      *> definition return the function, so the two values are one
      *> instant. The program waits for the clock to change between the
      *> two invocations and invokes the first method again at the end.
      *> Fails if a method takes a time of its own: of its translation,
      *> of its first execution or of each reference.
       IDENTIFICATION DIVISION.
       CLASS-ID. WCMCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FSTAMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-S PIC X(21).
       PROCEDURE DIVISION RETURNING L-S.
           MOVE FUNCTION WHEN-COMPILED TO L-S.
       END METHOD FSTAMP.
       END FACTORY.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. OSTAMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-S PIC X(21).
       PROCEDURE DIVISION RETURNING L-S.
           MOVE FUNCTION WHEN-COMPILED TO L-S.
       END METHOD OSTAMP.
       END OBJECT.
       END CLASS WCMCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCMMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WCMCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE WCMCLS.
       01  S-F PIC X(21).
       01  S-O PIC X(21).
       01  S-F2 PIC X(21).
       01  T-0 PIC X(21).
       01  T-1 PIC X(21).
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE WCMCLS "New" RETURNING O.
           INVOKE WCMCLS "FSTAMP" RETURNING S-F.
           MOVE FUNCTION CURRENT-DATE TO T-0.
           MOVE T-0 TO T-1.
           PERFORM UNTIL T-1 NOT = T-0
               MOVE FUNCTION CURRENT-DATE TO T-1
           END-PERFORM.
           INVOKE O "OSTAMP" RETURNING S-O.
           INVOKE WCMCLS "FSTAMP" RETURNING S-F2.
           IF S-F (1:14) IS NUMERIC DISPLAY "A TIME" END-IF.
           IF S-O = S-F
               DISPLAY "OBJECT AND FACTORY SAME"
           ELSE
               DISPLAY "OBJECT AND FACTORY DIFFER"
           END-IF.
           IF S-F2 = S-F
               DISPLAY "SECOND REFERENCE SAME"
           ELSE
               DISPLAY "SECOND REFERENCE DIFFERS"
           END-IF.
           STOP RUN.
       END PROGRAM WCMMAIN.
