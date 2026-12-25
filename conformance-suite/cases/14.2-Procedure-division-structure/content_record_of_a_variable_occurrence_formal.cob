*>--- conformance-case
*> id: content_record_of_a_variable_occurrence_formal
*> rules: [GR-14.2.3-9, 2014-GR-14.2.3-9, 2002-GR-14.1.3-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.2.3 GR9: for a program with a program-specifier and for a CALL statement with the NESTED phrase, the record
*> allocated for an argument passed by content is "a data item with the same description and the same number of bytes as
*> the formal parameter, where the maximum length is used if the formal parameter is described as a variable-occurrence
*> data item".
*> The argument has three positions, "2AB". The formal parameter has a count and a table of 1 to 5 elements, six
*> positions at most. The program prints what it received, raises the count to five, stores the five elements and prints
*> all six positions; the argument stays as it was.
*> Fails if the record has the length of the argument or the length that the count gives when the program starts.
IDENTIFICATION DIVISION.
PROGRAM-ID. CRVOFP IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 L.
   05 LN PIC 9.
   05 LT PIC X OCCURS 1 TO 5 DEPENDING ON LN.
PROCEDURE DIVISION USING L.
END PROGRAM CRVOFP.
IDENTIFICATION DIVISION.
PROGRAM-ID. CRVOFM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM CRVOFP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(3) VALUE "2AB".
01 B PIC X(3) VALUE "2CD".
PROCEDURE DIVISION.
MAIN-PARA.
    CALL CRVOFP USING BY CONTENT A
    CALL "CRVOFN" AS NESTED USING BY CONTENT B
    DISPLAY "ARGUMENTS [" A "] [" B "]"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. CRVOFN.
DATA DIVISION.
LINKAGE SECTION.
01 L.
   05 LN PIC 9.
   05 LT PIC X OCCURS 1 TO 5 DEPENDING ON LN.
PROCEDURE DIVISION USING L.
MAIN-PARA.
    DISPLAY "NESTED [" L "]"
    MOVE 5 TO LN
    MOVE "Q" TO LT(1)
    MOVE "R" TO LT(2)
    MOVE "S" TO LT(3)
    MOVE "T" TO LT(4)
    MOVE "U" TO LT(5)
    DISPLAY "NESTED [" L "]"
    GOBACK.
END PROGRAM CRVOFN.
END PROGRAM CRVOFM.
IDENTIFICATION DIVISION.
PROGRAM-ID. CRVOFP.
DATA DIVISION.
LINKAGE SECTION.
01 L.
   05 LN PIC 9.
   05 LT PIC X OCCURS 1 TO 5 DEPENDING ON LN.
PROCEDURE DIVISION USING L.
MAIN-PARA.
    DISPLAY "SPECIFIER [" L "]"
    MOVE 5 TO LN
    MOVE "V" TO LT(1)
    MOVE "W" TO LT(2)
    MOVE "X" TO LT(3)
    MOVE "Y" TO LT(4)
    MOVE "Z" TO LT(5)
    DISPLAY "SPECIFIER [" L "]"
    GOBACK.
END PROGRAM CRVOFP.
