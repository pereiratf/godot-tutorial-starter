using Godot;

// Autoload (Project > Project Settings > Globals): existe uma única vez e sobrevive às trocas de cena.
public partial class GameManager : Node
{
    // Acesso global: GameManager.Instance.AddScore(1)
    public static GameManager Instance { get; private set; }

    [Signal] public delegate void ScoreChangedEventHandler(int score);
    [Signal] public delegate void LivesChangedEventHandler(int lives);

    public int Score { get; private set; }
    public int Lives { get; private set; } = 3;

    public override void _Ready() => Instance = this;

    public void AddScore(int amount)
    {
        Score += amount;
        EmitSignal(SignalName.ScoreChanged, Score);
    }

    public void LoseLife()
    {
        Lives--;
        EmitSignal(SignalName.LivesChanged, Lives);
    }

    // Chamado ao (re)começar uma partida
    public void Reset()
    {
        Score = 0;
        Lives = 3;
        EmitSignal(SignalName.ScoreChanged, Score);
        EmitSignal(SignalName.LivesChanged, Lives);
    }

    public void GameOver()
    {
        SceneTransition.Instance.ChangeScene("res://Scenes/UI/game_over.tscn");
    }

    public void Victory()
    {
        SceneTransition.Instance.ChangeScene("res://Scenes/UI/vitoria.tscn");
    }
}
