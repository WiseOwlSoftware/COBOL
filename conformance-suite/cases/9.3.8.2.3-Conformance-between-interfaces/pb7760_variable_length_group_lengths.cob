      *>--- conformance-case
      *> id: pb7760_variable_length_group_lengths
      *> rules: [GR-9.3.8.2.3-p4,
      *>    GR-9.3.8.2.3-9, 2014-GR-9.3.8.1.2-p3, GR-9.3.5.3-7,
      *>    2014-GR-9.3.5.2-7, GR-14.2.3-8, 2014-SR-11.7.2-9,
      *>    2014-SR-11.8.2-2]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> kb/Work PB7760. §2023:9.3.8.2.3 (§2014:9.3.8.1.2 p3):
      *>   "Variable-length groups conform if they are compatible
      *>   groups, and all variable-length data items correspond to
      *>   variable-length data items".
      *> The rule asks no length, where the paragraph before it asks an
      *>   alphanumeric group for an "elementary alphanumeric data item
      *>   of the same length"; and §2023:8.5.1.12.2 (§2014:8.5.1.9.1)
      *>   defines compatibility "For groups of unequal lengths". So the
      *>   four descriptions of G here, whose S and E start at relative
      *>   byte position 2 and whose T is of 7 (the interface), 5 (the
      *>   superclass), 9 and 3 positions (the overrides), conform:
      *>   a compiler that asks one length refuses the program.
      *> What the overriding method sees is the argument itself:
      *>   §2023:14.2.3 GR8 "If the argument is passed by reference, the
      *>   activated runtime element operates as if the formal parameter
      *>   occupies the same storage area as the argument."
      *>   Its T of 9 over an argument's T of 9 is all nine, though the
      *>   method the INVOKE names describes 5 (or 7): 123456789. The T
      *>   of 9 over an argument of 5 is asked for its first five
      *>   positions only, the ones the argument has.
      *>   Its T of 3 over an argument of 9 sees and changes the first
      *>   three: sss456789.
      *>   The same holds through the class, the interface and the
      *>   universal object reference.
      *>   S becomes the method's S, and the MOVE to E(3) raises E's
      *>   capacity to 3 in the argument (§2023:8.5.1.9.3).
      *> GIVE of the override returns nine positions into a receiver of
      *>   nine: 123456789.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB60VI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 H PIC X(2).
          05 S PIC X DYNAMIC LENGTH.
          05 E PIC X(2) OCCURS DYNAMIC FROM 1 TO 4.
          05 T PIC X(7).
       PROCEDURE DIVISION USING BY REFERENCE G.
       END METHOD TAKE.
       IDENTIFICATION DIVISION.
       METHOD-ID. GIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R.
          05 H PIC X(2).
          05 S PIC X DYNAMIC LENGTH.
          05 E PIC X(2) OCCURS DYNAMIC FROM 1 TO 4.
          05 T PIC X(7).
       PROCEDURE DIVISION RETURNING R.
       END METHOD GIVE.
       END INTERFACE PB60VI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB60VB INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB60VI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB60VI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 H PIC X(2).
          05 S PIC X DYNAMIC LENGTH.
          05 E PIC X(2) OCCURS DYNAMIC FROM 1 TO 4.
          05 T PIC X(5).
       PROCEDURE DIVISION USING BY REFERENCE G.
           DISPLAY "BASE " H "/" S "/" E(1) E(2) "/" T "/".
           MOVE "zz" TO H.
           MOVE "base-s" TO S.
           MOVE "b3" TO E(3).
           MOVE ALL "b" TO T.
       END METHOD TAKE.
       IDENTIFICATION DIVISION.
       METHOD-ID. GIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R.
          05 H PIC X(2).
          05 S PIC X DYNAMIC LENGTH.
          05 E PIC X(2) OCCURS DYNAMIC FROM 1 TO 4.
          05 T PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "rr" TO H.
           MOVE "base" TO S.
           MOVE "r1" TO E(1).
           MOVE "123456789" TO T.
       END METHOD GIVE.
       END OBJECT.
       END CLASS PB60VB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB60VL INHERITS PB60VB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB60VB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 H PIC X(2).
          05 S PIC X DYNAMIC LENGTH.
          05 E PIC X(2) OCCURS DYNAMIC FROM 1 TO 4.
          05 T PIC X(9).
       PROCEDURE DIVISION USING BY REFERENCE G.
           IF H = "a9"
               DISPLAY "LONG " H "/" S "/" E(1) E(2) "/" T "/"
           ELSE
               DISPLAY "LONG " H "/" S "/" E(1) E(2) "/" T(1:5) "/"
           END-IF.
           MOVE "zz" TO H.
           MOVE "long-s" TO S.
           MOVE "l3" TO E(3).
           MOVE ALL "l" TO T.
       END METHOD TAKE.
       IDENTIFICATION DIVISION.
       METHOD-ID. GIVE OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R.
          05 H PIC X(2).
          05 S PIC X DYNAMIC LENGTH.
          05 E PIC X(2) OCCURS DYNAMIC FROM 1 TO 4.
          05 T PIC X(9).
       PROCEDURE DIVISION RETURNING R.
           MOVE "rr" TO H.
           MOVE "long" TO S.
           MOVE "r1" TO E(1).
           MOVE "123456789" TO T.
       END METHOD GIVE.
       END OBJECT.
       END CLASS PB60VL.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB60VS INHERITS PB60VB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB60VB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 H PIC X(2).
          05 S PIC X DYNAMIC LENGTH.
          05 E PIC X(2) OCCURS DYNAMIC FROM 1 TO 4.
          05 T PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE G.
           DISPLAY "SHORT " H "/" S "/" E(1) E(2) "/" T "/".
           MOVE "zz" TO H.
           MOVE "short-s" TO S.
           MOVE "s3" TO E(3).
           MOVE ALL "s" TO T.
       END METHOD TAKE.
       IDENTIFICATION DIVISION.
       METHOD-ID. GIVE OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R.
          05 H PIC X(2).
          05 S PIC X DYNAMIC LENGTH.
          05 E PIC X(2) OCCURS DYNAMIC FROM 1 TO 4.
          05 T PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "rr" TO H.
           MOVE "short" TO S.
           MOVE "r1" TO E(1).
           MOVE "123456789" TO T.
       END METHOD GIVE.
       END OBJECT.
       END CLASS PB60VS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7760A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB60VB
           CLASS PB60VL
           CLASS PB60VS
           INTERFACE PB60VI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB60VB.
       01 I USAGE OBJECT REFERENCE PB60VI.
       01 U USAGE OBJECT REFERENCE.
       01 G5.
          05 H PIC X(2).
          05 S PIC X DYNAMIC LENGTH.
          05 E PIC X(2) OCCURS DYNAMIC FROM 1 TO 4.
          05 T PIC X(5).
       01 G9.
          05 H PIC X(2).
          05 S PIC X DYNAMIC LENGTH.
          05 E PIC X(2) OCCURS DYNAMIC FROM 1 TO 4.
          05 T PIC X(9).
       PROCEDURE DIVISION.
           INVOKE PB60VB "NEW" RETURNING O.
           SET I TO O.
           SET U TO O.
           MOVE "a5" TO H OF G5.
           MOVE "dyn" TO S OF G5.
           MOVE "e1" TO E OF G5(1).
           MOVE "e2" TO E OF G5(2).
           MOVE "123456789" TO T OF G5.
           INVOKE O "TAKE" USING G5.
           DISPLAY "  " H OF G5 "/" S OF G5 "/" E OF G5(1)
               E OF G5(2) E OF G5(3) "/" T OF G5 "/".
           MOVE "a9" TO H OF G9.
           MOVE "dyn" TO S OF G9.
           MOVE "e1" TO E OF G9(1).
           MOVE "e2" TO E OF G9(2).
           MOVE "123456789" TO T OF G9.
           INVOKE O "TAKE" USING G9.
           DISPLAY "  " H OF G9 "/" S OF G9 "/" E OF G9(1)
               E OF G9(2) E OF G9(3) "/" T OF G9 "/".
           MOVE "a9" TO H OF G9.
           MOVE "dyn" TO S OF G9.
           MOVE "e1" TO E OF G9(1).
           MOVE "e2" TO E OF G9(2).
           MOVE "123456789" TO T OF G9.
           INVOKE I "TAKE" USING G9.
           DISPLAY "  " H OF G9 "/" S OF G9 "/" E OF G9(1)
               E OF G9(2) E OF G9(3) "/" T OF G9 "/".
           MOVE "a9" TO H OF G9.
           MOVE "dyn" TO S OF G9.
           MOVE "e1" TO E OF G9(1).
           MOVE "e2" TO E OF G9(2).
           MOVE "123456789" TO T OF G9.
           INVOKE U "TAKE" USING G9.
           DISPLAY "  " H OF G9 "/" S OF G9 "/" E OF G9(1)
               E OF G9(2) E OF G9(3) "/" T OF G9 "/".
           INVOKE PB60VL "NEW" RETURNING O.
           SET I TO O.
           SET U TO O.
           MOVE "a5" TO H OF G5.
           MOVE "dyn" TO S OF G5.
           MOVE "e1" TO E OF G5(1).
           MOVE "e2" TO E OF G5(2).
           MOVE "123456789" TO T OF G5.
           INVOKE O "TAKE" USING G5.
           DISPLAY "  " H OF G5 "/" S OF G5 "/" E OF G5(1)
               E OF G5(2) E OF G5(3) "/" T OF G5 "/".
           MOVE "a9" TO H OF G9.
           MOVE "dyn" TO S OF G9.
           MOVE "e1" TO E OF G9(1).
           MOVE "e2" TO E OF G9(2).
           MOVE "123456789" TO T OF G9.
           INVOKE O "TAKE" USING G9.
           DISPLAY "  " H OF G9 "/" S OF G9 "/" E OF G9(1)
               E OF G9(2) E OF G9(3) "/" T OF G9 "/".
           MOVE "a9" TO H OF G9.
           MOVE "dyn" TO S OF G9.
           MOVE "e1" TO E OF G9(1).
           MOVE "e2" TO E OF G9(2).
           MOVE "123456789" TO T OF G9.
           INVOKE I "TAKE" USING G9.
           DISPLAY "  " H OF G9 "/" S OF G9 "/" E OF G9(1)
               E OF G9(2) E OF G9(3) "/" T OF G9 "/".
           MOVE "a9" TO H OF G9.
           MOVE "dyn" TO S OF G9.
           MOVE "e1" TO E OF G9(1).
           MOVE "e2" TO E OF G9(2).
           MOVE "123456789" TO T OF G9.
           INVOKE U "TAKE" USING G9.
           DISPLAY "  " H OF G9 "/" S OF G9 "/" E OF G9(1)
               E OF G9(2) E OF G9(3) "/" T OF G9 "/".
           INVOKE O "GIVE" RETURNING G9.
           DISPLAY "  " H OF G9 "/" S OF G9 "/" E OF G9(1) "/"
               T OF G9 "/".
           INVOKE PB60VS "NEW" RETURNING O.
           SET I TO O.
           SET U TO O.
           MOVE "a5" TO H OF G5.
           MOVE "dyn" TO S OF G5.
           MOVE "e1" TO E OF G5(1).
           MOVE "e2" TO E OF G5(2).
           MOVE "123456789" TO T OF G5.
           INVOKE O "TAKE" USING G5.
           DISPLAY "  " H OF G5 "/" S OF G5 "/" E OF G5(1)
               E OF G5(2) E OF G5(3) "/" T OF G5 "/".
           MOVE "a9" TO H OF G9.
           MOVE "dyn" TO S OF G9.
           MOVE "e1" TO E OF G9(1).
           MOVE "e2" TO E OF G9(2).
           MOVE "123456789" TO T OF G9.
           INVOKE O "TAKE" USING G9.
           DISPLAY "  " H OF G9 "/" S OF G9 "/" E OF G9(1)
               E OF G9(2) E OF G9(3) "/" T OF G9 "/".
           MOVE "a9" TO H OF G9.
           MOVE "dyn" TO S OF G9.
           MOVE "e1" TO E OF G9(1).
           MOVE "e2" TO E OF G9(2).
           MOVE "123456789" TO T OF G9.
           INVOKE I "TAKE" USING G9.
           DISPLAY "  " H OF G9 "/" S OF G9 "/" E OF G9(1)
               E OF G9(2) E OF G9(3) "/" T OF G9 "/".
           MOVE "a9" TO H OF G9.
           MOVE "dyn" TO S OF G9.
           MOVE "e1" TO E OF G9(1).
           MOVE "e2" TO E OF G9(2).
           MOVE "123456789" TO T OF G9.
           INVOKE U "TAKE" USING G9.
           DISPLAY "  " H OF G9 "/" S OF G9 "/" E OF G9(1)
               E OF G9(2) E OF G9(3) "/" T OF G9 "/".
           STOP RUN.
       END PROGRAM PB7760A.
