using System.Linq;
using Godot;
using Economicus.Sim;

namespace Economicus.Game;

[GlobalClass]
public partial class SimHost : Node
{
	[Signal]
	public delegate void TickAdvancedEventHandler();

	public double TicksPerSecond { get; set; } = 4.0;
	public bool Paused { get; set; }

	private Simulation _sim = null!;
	private double _accumulator;

	public override void _Ready() => _sim = new Simulation();

	public override void _Process(double delta)
	{
		if (Paused || TicksPerSecond <= 0.0) return;

		_accumulator += delta * TicksPerSecond;
		bool stepped = false;
		while (_accumulator >= 1.0)
		{
			_accumulator -= 1.0;
			_sim.Step();
			stepped = true;
		}

		if (stepped)
			EmitSignal(SignalName.TickAdvanced);
	}

	public int GetTick() => _sim.Tick;

	public string[] BuildingNames() => _sim.Region.Buildings.Select(b => b.Recipe.Name).ToArray();

	public double[] TickAxis()
	{
		int n = _sim.Region.PriceHistory[Goods.Food.Id].Count;
		var x = new double[n];
		for (int i = 0; i < n; i++) x[i] = i;
		return x;
	}

	public double[] PriceSeries(string good) => _sim.Region.PriceHistory[good].ToArray();

	public double[] StockSeries(string good) => _sim.Region.StockHistory[good].ToArray();

	public double CurrentPrice(string good) => _sim.Region.Market.Price[good];

	public double CurrentStock(string good) => _sim.Region.StockOf(good);

	public void SetSpeed(double ticksPerSecond) => TicksPerSecond = ticksPerSecond;

	public void TogglePause() => Paused = !Paused;
}
