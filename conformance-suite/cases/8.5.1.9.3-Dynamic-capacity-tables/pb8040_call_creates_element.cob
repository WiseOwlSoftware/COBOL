*>--- conformance-case
*> id: pb8040_call_creates_element
*> rules: [GR-8.5.1.9.3-p1, 2014-GR-8.5.1.6.3.2-p1, SR-14.9.4.3-5, 2014-SR-14.9.4.2-5]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*> portable: unverified
*>---
*> Fails if the reference does not create the element, or creates it without its initial value.
      *> kb/Work PB8040. An argument passed BY REFERENCE is a receiving operand: "Identifier-2 is a receiving operand"
      *> (2023:14.9.4.3 SR5; 2014:14.9.4.2 SR5), and "When a reference is made to a dynamic-capacity table as a receiving
      *> operand with a subscript that exceeds the current capacity of the table, a new element is automatically created"
      *> (2023:8.5.1.9.3; 2014:8.5.1.6.3.2), whether or not the called program stores into it.
      *>  1  EMP stores nothing; element 3 exists after the CALL.
      *>  2  RDR displays element 4, which INITIALIZED gave its VALUE, 7.
      *>  3  a group element.
      *>  4  BY CONTENT with element 2 that exists: a sending operand, nothing changes.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8040CE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 U.
   02 N PIC 9(3) OCCURS DYNAMIC CAPACITY IN UC INITIALIZED VALUE 7.
01 V.
   02 G OCCURS DYNAMIC CAPACITY IN VC INITIALIZED.
      03 GA PIC 9 VALUE 1.
      03 GB PIC 9 VALUE 2.
01 L PIC 99.
PROCEDURE DIVISION.
    CALL "PB8040EMP" USING BY REFERENCE N (3)
    MOVE UC TO L
    DISPLAY "1 " L (1:)
    CALL "PB8040RDR" USING BY REFERENCE N (4)
    MOVE UC TO L
    DISPLAY "2 " L (1:)
    CALL "PB8040EMG" USING BY REFERENCE G (2)
    MOVE VC TO L
    DISPLAY "3 " L (1:) " " G (2)
    CALL "PB8040EMG" USING BY CONTENT G (2)
    MOVE VC TO L
    DISPLAY "4 " L (1:)
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8040EMP.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(3).
PROCEDURE DIVISION USING P.
    GOBACK.
END PROGRAM PB8040EMP.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8040RDR.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(3).
PROCEDURE DIVISION USING P.
    DISPLAY "P=" P (1:)
    GOBACK.
END PROGRAM PB8040RDR.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8040EMG.
DATA DIVISION.
LINKAGE SECTION.
01 P.
   02 PA PIC 9.
   02 PB PIC 9.
PROCEDURE DIVISION USING P.
    GOBACK.
END PROGRAM PB8040EMG.
END PROGRAM PB8040CE.
