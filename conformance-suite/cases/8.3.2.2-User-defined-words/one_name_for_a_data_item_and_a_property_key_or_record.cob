*>--- conformance-case
*> id: one_name_for_a_data_item_and_a_property_key_or_record
*> rules: [SR-8.3.2.2-3, 2014-SR-8.3.1.1.1-3, 2002-SR-8.3.1.1.1-3, 2014-GR-8.3.1.1.1-p2]
*> accept: {from: 2002}
*> requires: [A.3-40]
*> source-format: free
*>---
*> §2023:8.3.2.2 item 3: "the same name may be used as any of the following types of user-defined words:" constant-name, data-name,
*> property-name, record-key-name and record-name. The program uses each of three words as the data-name of an item of WS-GROUP and as
*> a word of another of these types:
*>  COLOUR  also the property-name of the class S23SNC,
*>  RK      also the record-key-name of the file F1, the key made of KB then KA,
*>  LINE-R  also the record-name of F1.
*> Each reference is made unique by its qualifier, the group, the object or the file. The values are different, so a word that
*> referred to the other declaration would show the other value. The record read is the one with KB = Y and KA = 1.
*> Item 3 of §2002:8.3.1.1.1 and of §2014:8.3.1.1.1 says the same.
*> Fails if a second declaration of the word is refused or hides the first.
*> §2014:8.3.1.1.1 p2 lists the types of user-defined words. RK is a record-key-name: the program declares and uses
*> it.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23SNM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS S23SNC
    PROPERTY COLOUR.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "s23snm.dat" ORGANIZATION INDEXED ACCESS MODE RANDOM
        RECORD KEY IS RK SOURCE IS KB KA.
DATA DIVISION.
FILE SECTION.
FD F1.
01 LINE-R.
    05 KA PIC X.
    05 INFO PIC X(4).
    05 KB PIC X.
WORKING-STORAGE SECTION.
01 WS-GROUP.
    05 COLOUR PIC X(5) VALUE "WS-CO".
    05 RK PIC X(5) VALUE "WS-RK".
    05 LINE-R PIC X(5) VALUE "WS-LR".
01 PET USAGE OBJECT REFERENCE S23SNC.
01 W PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    INVOKE S23SNC "NEW" RETURNING PET
    MOVE COLOUR OF PET TO W
    DISPLAY "PROPERTY " W
    DISPLAY "DATA     " COLOUR OF WS-GROUP
    OPEN OUTPUT F1
    MOVE "1F1X1X" TO LINE-R OF F1
    WRITE LINE-R OF F1 END-WRITE
    MOVE "1F1Y1Y" TO LINE-R OF F1
    WRITE LINE-R OF F1 END-WRITE
    CLOSE F1
    OPEN INPUT F1
    MOVE "Y" TO KB
    MOVE "1" TO KA
    READ F1 KEY IS RK OF F1 INVALID KEY DISPLAY "NO RECORD" END-READ
    DISPLAY "KEY      " INFO
    DISPLAY "DATA     " RK OF WS-GROUP
    DISPLAY "RECORD   " LINE-R OF F1
    DISPLAY "DATA     " LINE-R OF WS-GROUP
    CLOSE F1
    STOP RUN.
END PROGRAM S23SNM.
IDENTIFICATION DIVISION.
CLASS-ID. S23SNC INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 COLOUR PIC X(5) VALUE "GREEN" PROPERTY.
PROCEDURE DIVISION.
END OBJECT.
END CLASS S23SNC.
