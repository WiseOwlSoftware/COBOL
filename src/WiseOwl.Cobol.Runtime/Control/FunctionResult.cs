// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The temporary a function of another compilation places its numeric result in (ISO §2023:8.4.3.2.4 GR1; §2023:14.6.5 "the content of the data item referenced by that
/// RETURNING phrase"). The content need not be a number: the function can store any characters into its returning item through a redefinition, and a zero can
/// carry a minus sign. The activating element cannot know that, for the external repository and a function prototype hold the item's description only. So the temporary holds what the function
/// delivered: the value of an item the function holds as a value, and the storage image of one it holds as characters. A reader of the value tests which it is; a reader of the content
/// has the image made when it asks.
/// <para>Generated code reaches it as the <see cref="ManagedPointer{T}"/> of its image (<see cref="Carrier"/>), as it reaches a formal parameter's storage, so every reader of an
/// item stored as its image reads it; the decodes below are those of <see cref="NumericImage"/> over that image, without making it.</para>
/// </summary>
[GeneratedCodeCallable]
public sealed class FunctionResult
{
    private readonly NumProfile _item;
    private Int128 _value;
    private bool _holdsValue = true;
    private string? _image;   // the content when no value is held, else the value's image once a reader asked for it

    private FunctionResult(in NumProfile item) => _item = item;

    /// <summary>The storage of a temporary described by <paramref name="item"/>, which holds zero until a function places its result there.</summary>
    /// <param name="item">The description of the function's returning item.</param>
    [GeneratedCodeCallable]
    public static ManagedPointer<string> Carrier(in NumProfile item)
    {
        var result = new FunctionResult(item);
        return ManagedPointer<string>.OverResult(result, () => result.Image, image => result.Image = image);
    }

    /// <summary>The content as the characters of the item's storage.</summary>
    internal string Image
    {
        get => _image ??= NumericImage.FormatImage(_value, _item);
        set => (_image, _holdsValue) = (value, false);
    }

    /// <summary>Place <paramref name="value"/>, held by an item described by <paramref name="sent"/>. False, and nothing is placed, when the two descriptions are not one
    /// (§2023:14.8.3.3): the value's image under this item's own description is then what arrives.</summary>
    internal bool TryPlace(Int128 value, in NumProfile sent)
    {
        if (!sent.ConformsTo(_item)) return false;
        (_value, _image, _holdsValue) = (value, null, true);
        return true;
    }

    /// <summary><see cref="NumericImage.ParseImage"/> of the result.</summary>
    /// <param name="carrier">The temporary's storage, from <see cref="Carrier"/>.</param>
    /// <param name="item">The description of the function's returning item.</param>
    [GeneratedCodeCallable]
    public static Int128 Parse(ManagedPointer<string> carrier, in NumProfile item) =>
        carrier.Result is { _holdsValue: true } result ? result._value : NumericImage.ParseImage(carrier.Value, item);

    /// <summary><see cref="NumericImage.ParseImageSending"/> of the result: a value is always valid content (§2023:14.6.13.2 GR2).</summary>
    /// <param name="carrier">The temporary's storage, from <see cref="Carrier"/>.</param>
    /// <param name="item">The description of the function's returning item.</param>
    [GeneratedCodeCallable]
    public static Int128 ParseSending(ManagedPointer<string> carrier, in NumProfile item) =>
        carrier.Result is { _holdsValue: true } result ? result._value : NumericImage.ParseImageSending(carrier.Value, item);

    /// <summary><see cref="NumericImage.ParseImageSelector"/> of the result.</summary>
    /// <param name="carrier">The temporary's storage, from <see cref="Carrier"/>.</param>
    /// <param name="item">The description of the function's returning item.</param>
    [GeneratedCodeCallable]
    public static Int128 ParseSelector(ManagedPointer<string> carrier, in NumProfile item) =>
        carrier.Result is { _holdsValue: true } result ? result._value : NumericImage.ParseImageSelector(carrier.Value, item);

    /// <summary><see cref="ZonedImage.ImageIsNegative"/> of the result: the sign its content carries.</summary>
    /// <param name="carrier">The temporary's storage, from <see cref="Carrier"/>.</param>
    /// <param name="item">The description of the function's returning item.</param>
    [GeneratedCodeCallable]
    public static bool IsNegative(ManagedPointer<string> carrier, in NumProfile item) =>
        carrier.Result is { _holdsValue: true } result ? result._value < 0 : ZonedImage.ImageIsNegative(carrier.Value, item);
}
