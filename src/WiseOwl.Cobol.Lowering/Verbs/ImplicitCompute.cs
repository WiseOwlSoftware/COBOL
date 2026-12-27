namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>Whether the conversion of an operand into an item is a statement the standard states as a COMPUTE, and with which phrase: the arithmetic expression of a report
/// item's SOURCE clause (§2023:13.18.53.4 GR2) and the ROUNDED form of a sum counter's presentation (§2023:13.18.54.4 GR4).</summary>
internal enum ImplicitCompute
{
    /// <summary>The conversion is a MOVE.</summary>
    None,

    /// <summary>A COMPUTE without the ROUNDED phrase.</summary>
    Unrounded,

    /// <summary>A COMPUTE with the ROUNDED phrase.</summary>
    Rounded,
}
