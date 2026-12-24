*>--- conformance-case
*> id: 2002-GR-12_3_4_11_3-4-2
*> rules: [2002-GR-12.3.4.11.3-4]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.3.4.11.3 GR4: "that associated with feature-name-1 by the implementor". WiseOwl COBOL's determination
*> (docs/CONFORMANCE.md 2002-DOC-B.1-118): the feature-names are BINARY-SEQUENTIAL, which frames each record by a length
*> prefix of 4 bytes, and LINE-SEQUENTIAL, which ends each record with a line end. The program writes two records of
*> different length under each name and reads the file back byte by byte: the size of the file and the place of the
*> records show the method (# a character below the space, / a line feed; a carriage return, which only some hosts
*> write, is left out). This test pins the two methods; record_delimiter_method_of_a_feature_name, a test of the suite,
*> shows that a name has one method.
IDENTIFICATION DIVISION.
PROGRAM-ID. RECDELF.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FB ASSIGN TO "RECDELB.DAT"
        ORGANIZATION IS SEQUENTIAL
        RECORD DELIMITER IS BINARY-SEQUENTIAL.
    SELECT FL ASSIGN TO "RECDELL.DAT"
        ORGANIZATION IS SEQUENTIAL
        RECORD DELIMITER IS LINE-SEQUENTIAL.
    SELECT CHB ASSIGN TO "RECDELB.DAT"
        ORGANIZATION IS SEQUENTIAL.
    SELECT CHL ASSIGN TO "RECDELL.DAT"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD  FB RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
    DEPENDING ON WS-LEN.
01  FB-REC PIC X(20).
FD  FL RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
    DEPENDING ON WS-LEN.
01  FL-REC PIC X(20).
FD  CHB.
01  CHB-REC PIC X.
FD  CHL.
01  CHL-REC PIC X.
WORKING-STORAGE SECTION.
01  WS-LEN PIC 99.
01  WS-EOF PIC X.
01  WS-N PIC 999.
01  WS-NE PIC ZZ9.
01  WS-B PIC X.
01  WS-LINE PIC X(200).
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT FB FL
    MOVE 3 TO WS-LEN
    MOVE "ABC" TO FB-REC FL-REC
    WRITE FB-REC
    WRITE FL-REC
    MOVE 5 TO WS-LEN
    MOVE "HELLO" TO FB-REC FL-REC
    WRITE FB-REC
    WRITE FL-REC
    CLOSE FB FL
    OPEN INPUT CHB CHL
    PERFORM RESET-LINE
    PERFORM UNTIL WS-EOF = "Y"
        READ CHB
            AT END MOVE "Y" TO WS-EOF
            NOT AT END MOVE CHB-REC TO WS-B PERFORM TAKE-BYTE
        END-READ
    END-PERFORM
    MOVE WS-N TO WS-NE
    DISPLAY "BINARY " WS-NE " [" WS-LINE (1:WS-N) "]"
    PERFORM RESET-LINE
    PERFORM UNTIL WS-EOF = "Y"
        READ CHL
            AT END MOVE "Y" TO WS-EOF
            NOT AT END MOVE CHL-REC TO WS-B PERFORM TAKE-BYTE
        END-READ
    END-PERFORM
    MOVE WS-N TO WS-NE
    DISPLAY "LINE   " WS-NE " [" WS-LINE (1:WS-N) "]"
    CLOSE CHB CHL
    STOP RUN.
RESET-LINE.
    MOVE "N" TO WS-EOF MOVE 0 TO WS-N MOVE SPACES TO WS-LINE.
TAKE-BYTE.
    ADD 1 TO WS-N
    IF WS-B = X"0A" MOVE "/" TO WS-LINE (WS-N:1)
    ELSE IF WS-B = X"0D" SUBTRACT 1 FROM WS-N
    ELSE IF WS-B < SPACE MOVE "#" TO WS-LINE (WS-N:1)
    ELSE MOVE WS-B TO WS-LINE (WS-N:1)
    END-IF END-IF END-IF.
