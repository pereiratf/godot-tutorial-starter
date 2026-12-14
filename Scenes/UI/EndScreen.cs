using Godot;

// Tela de fim (game over). A mesma classe serve para qualquer tela com "jogar de novo".
public partial class EndScreen : Control
{
    public override void _Ready()
    {
        GetNode<Label>("%ScoreLabel").Text = $"Diamantes: {GameManager.Instance.Score}";
        GetNode<Button>("%RetryButton").GrabFocus(); // teclado/controle já começam no botão
    }

    // Conectado ao signal pressed do botão
    private void OnRetryPressed()
    {
        GameManager.Instance.Reset();
        SceneTransition.Instance.ChangeScene("res://Scenes/World/mapa_1.tscn");
    }
}
