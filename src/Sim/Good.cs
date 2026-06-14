using System.Collections.Generic;

namespace Economicus.Sim;

public sealed record Good(string Id, string Name);

public static class Goods
{
    public static readonly Good Grain = new("grain", "Grain");
    public static readonly Good Food = new("food", "Food");

    public static readonly IReadOnlyList<Good> All = new[] { Grain, Food };
}
