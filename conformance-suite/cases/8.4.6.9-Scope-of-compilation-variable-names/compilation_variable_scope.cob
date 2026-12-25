*>--- conformance-case
*> id: compilation_variable_scope
*> rules: [SR-8.4.6.9-p1,
*>    2002-SR-8.4.5.8-p1, 2014-SR-8.4.5.8-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.4.6.9: "The scope of a compilation-variable-name is from the point of definition to the end of the compilation group.
*> Compilation-variable-names may be referenced in compiler directives and in a constant entry."
*> CV is defined in the first program, between two of its statements: a directive before that point finds it not defined, one
*> after it finds it defined. The second program, another compilation unit of the group, defines nothing: its directive and its
*> constant entry see the value "FROM1" that the first one gave, and its own definition of CW, inside its contained program,
*> holds in the third program.
*> Fails if the variable is known before its definition, or is forgotten at the end of a program or of a contained program.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8CV1.
PROCEDURE DIVISION.
MAIN-P.
>>IF CV IS DEFINED
    DISPLAY "1: DEFINED TOO EARLY"
>>ELSE
    DISPLAY "1: NOT YET DEFINED"
>>END-IF
>>DEFINE CV AS "FROM1"
>>IF CV IS DEFINED
    DISPLAY "1: DEFINED"
>>ELSE
    DISPLAY "1: STILL NOT DEFINED"
>>END-IF
    CALL "S23C8CV2"
    CALL "S23C8CV3"
    STOP RUN.
END PROGRAM S23C8CV1.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8CV2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT FROM CV.
01 X PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
>>IF CV = "FROM1"
    MOVE K TO X
    DISPLAY "2: DIRECTIVE " X
>>ELSE
    DISPLAY "2: DIRECTIVE WRONG"
>>END-IF
    CALL "S23C8CVN"
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8CVN.
PROCEDURE DIVISION.
MAIN-P.
>>DEFINE CW AS "FROMN"
    DISPLAY "N: DEFINES CW"
    GOBACK.
END PROGRAM S23C8CVN.
END PROGRAM S23C8CV2.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8CV3.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K1 CONSTANT FROM CV.
01 K2 CONSTANT FROM CW.
01 X1 PIC X(5).
01 X2 PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    MOVE K1 TO X1
    MOVE K2 TO X2
    DISPLAY "3: " X1 " " X2
    GOBACK.
END PROGRAM S23C8CV3.
