using Godot;

// HUD: só mostra. Quem guarda os valores é o GameManager; o HUD escuta os signals dele.
public partial class Hud : CanvasLayer
{
    private Label _livesLabel;
    private Label _scoreLabel;

    public override void _Ready()
    {
        // "%Nome" = Nome Único na cena (clique direito no node > Access as Unique Name)
        _livesLabel = GetNode<Label>("%LivesLabel");
        _scoreLabel = GetNode<Label>("%ScoreLabel");

        // Escuta o GameManager e já mostra o valor inicial
        GameManager.Instance.LivesChanged += OnLivesChanged;
        GameManager.Instance.ScoreChanged += OnScoreChanged;
        OnLivesChanged(GameManager.Instance.Lives);
        OnScoreChanged(GameManager.Instance.Score);
    }

    // O GameManager vive mais que o HUD (é autoload): sem isso, ao trocar de cena
    // ele continuaria chamando um HUD que já foi apagado.
    public override void _ExitTree()
    {
        GameManager.Instance.LivesChanged -= OnLivesChanged;
        GameManager.Instance.ScoreChanged -= OnScoreChanged;
    }

    private void OnLivesChanged(int lives) => _livesLabel.Text = $"x {lives}";
    private void OnScoreChanged(int score) => _scoreLabel.Text = $"x {score}";
}
