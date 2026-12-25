*>--- conformance-case
*> id: pb988_end_markers
*> rules: [SR-10.7.3-1, SR-10.7.3-2, SR-10.7.3-3, SR-10.7.3-4, SR-10.7.3-5, SR-10.7.3-6, SR-10.7.3-7, SR-10.7.3-8,
*>    SR-10.7.3-9, FMT-10.7.2, 2002-SR-10.6.2-2, 2002-SR-10.6.2-4, 2002-SR-10.6.2-5, 2002-SR-10.6.2-6,
*>    2002-SR-10.6.2-7, 2002-SR-10.6.2-8, 2002-SR-10.6.2-9, 2014-GR-10.2-p1, 2014-SR-10.7.2-1, 2014-SR-10.7.2-2,
*>    2014-SR-10.7.2-3, 2014-SR-10.7.2-5, 2014-SR-10.7.2-7, 2014-SR-10.7.2-8, 2014-SR-10.7.2-9, 2014-GR-10.7.3-1,
*>    2014-SR-10.6.2-1, 2014-SR-10.7.2-4, 2014-SR-10.7.2-6, 2014-GR-10.3-p1, 2014-GR-11.1-p2, 2014-FMT-10.6.1,
*>    2014-FMT-10.7.1, 2014-FMT-11.5.1, 2014-FMT-14.2.1, 2002-GR-10.1-p1, 2002-GR-10.2-p1, 2002-FMT-10.5.1,
*>    2002-FMT-10.6.1, 2002-FMT-11.1.1, 2014-FMT-11.2.1, FMT-10.6.1, 2002-GR-10.6.3-1, GR-10.7.4-1, 2002-GR-11-p2,
*>    GR-11.1-p2, 2002-FMT-11.4.1, 2014-GR-8.3.1.1.1-p2]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> kb/Work PB988 -- every end-marker alternative of ISO 10.7.2,
      *> each written the way 10.7.3 permits.  The names are COBOL words,
      *> which compare case-insensitively (8.3.2.2), so a lowercase or
      *> mixed-case end marker is identical to its upper-case ID name:
      *>   SR2  END PROGRAM pb988n / Pb988M  -- the program-names declared
      *>   SR3  the contained PB988N's marker precedes PB988M's
      *>   SR7  END FUNCTION pb988f          -- the user-function-name
      *>   SR8  END PROGRAM pb988pp          -- the program-prototype-name
      *>   SR9  END FUNCTION pb988fp         -- the function-prototype-name
      *>   SR4  END CLASS Pb988c; SR6 END INTERFACE pb988i
      *>   SR5  END METHOD twice (a factory and an interface prototype),
      *>        and a bare END METHOD on the GET PROPERTY method (its
      *>        method-name-1 "shall be omitted")
      *>   SR1  PB988L, the LAST source unit, contains nothing and
      *>        precedes nothing, so it may omit its END PROGRAM.
      *> Expected (the statements run in order; 8.4.3.2.4 for the
      *> function, 14.9.23 for INVOKE, 8.4.3.9.4 GR1 for the property):
      *>   NESTED        the contained program PB988N
      *>   F=14          FUNCTION PB988F(7) returns 7 * 2
      *>   MAKE          the factory method MAKE
      *>   V=5           the GET PROPERTY method returns W-V VALUE 5
      *>   LAST          the last program PB988L
*> §2014:8.3.1.1.1 p2 lists the types of user-defined words. PB988C is a class-name (for object orientation), PB988FP
*> a function-prototype-name, PB988I an interface-name, MAKE a method-name, PB988PP a program-prototype-name, V a
*> property-name and PB988F a user-function-name: the program declares each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988PP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-A PIC 9.
       PROCEDURE DIVISION USING LK-A.
       END PROGRAM pb988pp.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB988FP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-B PIC 9.
       PROCEDURE DIVISION RETURNING LK-B.
       END FUNCTION pb988fp.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB988F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-X PIC 99.
       01 LK-R PIC 99.
       PROCEDURE DIVISION USING LK-X RETURNING LK-R.
       FMAIN.
           COMPUTE LK-R = LK-X * 2.
           GOBACK.
       END FUNCTION pb988f.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB988C
           FUNCTION PB988F
           PROPERTY V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB988C.
       01 R PIC 99.
       01  R-E PIC Z9.
       01  V-E1 PIC X.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB988N".
           COMPUTE R = FUNCTION PB988F(7).
           MOVE R TO R-E
           DISPLAY "F=" R-E.
           INVOKE PB988C "MAKE" RETURNING O.
           MOVE V OF O TO V-E1
           DISPLAY "V=" V-E1.
           CALL "PB988L".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988N.
       PROCEDURE DIVISION.
       NMAIN.
           DISPLAY "NESTED".
           GOBACK.
       END PROGRAM pb988n.
       END PROGRAM Pb988M.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB988I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD ping.
       END INTERFACE pb988i.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB988C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-O USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING LK-O.
       MMAIN.
           DISPLAY "MAKE".
           INVOKE SELF "NEW" RETURNING LK-O.
       END METHOD Make.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-V PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY V.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9.
       PROCEDURE DIVISION RETURNING LK-V.
       GMAIN.
           MOVE W-V TO LK-V.
       END METHOD.
       END OBJECT.
       END CLASS Pb988c.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988L.
       PROCEDURE DIVISION.
       LMAIN.
           DISPLAY "LAST".
           GOBACK.
