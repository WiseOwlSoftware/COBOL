// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

// THE COMPILATION GROUP: "A structured compilation group consists of zero, one, or more compilation
// units" (§2023:10.1). This grammar holds that skeleton (the group, the program unit and its nested programs,
// the END PROGRAM marker; the class and interface shells are CobolOO.g4's) and the import list, and nothing else
// (DESIGN-architecture-review §8.4; kb/Work PB2410): every other rule lives in the fragment of the clause or
// statement whose general format defines it — the divisions in CobolIdentification, CobolEnvironment, CobolData
// and CobolProcedure, each facility in its own. No rule name is defined in two grammar files
// (GrammarRuleUniquenessDriftTests), so the import order decides nothing.

parser grammar CobolParserCore;

options {
    tokenVocab = CobolLexer;
    superClass = CobolParserCoreBase;
}

// Virtual token: ZERO rewritten to ZERO_ARITH by token rewriter when
// adjacent to arithmetic operators. Keeps ZERO and ZERO_ARITH in
// completely disjoint grammar rules — zero ambiguity.
// Virtual token: EMBEDDED_BLOCK, an embedded precompiler block (EXEC ... END-EXEC) EmbeddedBlockReading made one
// token before the parse (kb/Work PB4341): see embeddedBlockStatement.
// Virtual token: PERFORM_INLINE, a PERFORM the inline format alone may take, its reserved word being no procedure-name
// (InlinePerformReading, kb/Work PB8562): see performStatement. No lexer rule emits any of these tokens.
tokens { ZERO_ARITH, EMBEDDED_BLOCK, PERFORM_INLINE }

import CobolIdentification, CobolEnvironment, CobolData, CobolProcedure, CobolExpressions, CobolReportWriter, CobolIO,
       CobolControlFlow, CobolOO, CobolScreen, CobolValidation, CobolCommunication, CobolWords;

// ==========================================
// CONTEXT-SENSITIVE KEYWORDS
// ==========================================
// The cobolWord rule — tokens that have special meaning in specific contexts but are NOT COBOL-85 reserved
// words, so they may also appear as user-defined names — is GENERATED into the imported grammar
// Grammar/Core/CobolWords.g4 from tests/version-matrix/cobol-words.json (the nameSlot=true rows) by
// scripts/gen-cobol-words.ps1 (rearchitecture PHASE 04, Group A). It is single-sourced with the lexer
// subscript-trigger set (Parsing/CobolLexerWordSet.g.cs) and cross-checked by CobolWordsDriftTests, so the
// three former hand-synced copies (this rule, the lexer DataNameTokens set, and the §2023:8.9 ReservedWords table)
// can no longer silently desync. Do NOT re-add the rule here: edit cobol-words.json and re-run the generator.

// --- top level ---
compilationUnit
    : compilationGroup* EOF
    ;

compilationGroup
    : (programUnit | classDefinition | interfaceDefinition)+   // OO/2002 rules live in Core/CobolOO.g4; introduction-gated post-bind by OoConstructGate.CheckClassDefinition / OoConstructGate.CheckInterfaceDefinition
    ;

programUnit
    : identificationDivision
      environmentDivision?
      dataDivision?
      procedureDivision?
      nestedProgram*
      endProgramHeader?
    ;

nestedProgram
    : identificationDivision
      environmentDivision?
      dataDivision?
      procedureDivision?
      nestedProgram*
      endProgramHeader
    ;

endProgramHeader
    : END (PROGRAM | FUNCTION) refProgramName1=programName DOT
    ;
