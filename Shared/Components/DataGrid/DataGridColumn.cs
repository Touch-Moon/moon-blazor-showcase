using Microsoft.AspNetCore.Components;

namespace moon_blazor_showcase.Components;

/// <summary>
/// Column definition for <see cref="DataGrid{TItem}"/>. Provide either
/// <see cref="CellText"/> (simple text) or <see cref="Cell"/> (rich content).
/// </summary>
/// <typeparam name="TItem">The row data type.</typeparam>
public sealed class DataGridColumn<TItem>
{
    /// <summary>Column header text rendered in a <c>&lt;th scope="col"&gt;</c>.</summary>
    public required string Header { get; init; }

    /// <summary>Simple text cell accessor. Used when <see cref="Cell"/> is null.</summary>
    public Func<TItem, string?>? CellText { get; init; }

    /// <summary>Rich cell render fragment. Takes precedence over <see cref="CellText"/> when set.</summary>
    public RenderFragment<TItem>? Cell { get; init; }

    /// <summary>Horizontal alignment of the header and data cells. Default: Start.</summary>
    public ColumnAlign Align { get; init; } = ColumnAlign.Start;

    /// <summary>Render this column's data cells as <c>&lt;th scope="row"&gt;</c> row headers.</summary>
    public bool IsRowHeader { get; init; }

    /// <summary>Optional CSS width value applied as an inline style (e.g. "120px", "20%").</summary>
    public string? Width { get; init; }
}

/// <summary>Column text alignment.</summary>
public enum ColumnAlign { Start, Center, End }
