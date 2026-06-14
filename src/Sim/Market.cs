using System;
using System.Collections.Generic;

namespace Economicus.Sim;

public sealed class Market
{
    public Dictionary<string, double> Price { get; } = new();

    public double MinPrice { get; init; } = 0.1;
    public double MaxPrice { get; init; } = 100.0;

    /// <summary>Price responsiveness to supply/demand imbalance, per tick.</summary>
    public double Responsiveness { get; init; } = 0.1;

    public void SetBasePrice(string good, double price) => Price[good] = price;

    public void UpdatePrice(string good, double supply, double demand)
    {
        double s = Math.Max(supply, 1e-6);
        double imbalance = (demand - s) / s;
        double next = Price[good] * (1.0 + Responsiveness * imbalance);
        Price[good] = Math.Clamp(next, MinPrice, MaxPrice);
    }
}
