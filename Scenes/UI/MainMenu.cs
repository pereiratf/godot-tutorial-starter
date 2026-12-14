using Godot;

public partial class MainMenu : Control
{
    public override void _Ready()
    {
        GetNode<Button>("%PlayButton").GrabFocus(); // dá para navegar só com o teclado
    }

    // Conectado ao signal pressed do botão Jogar
    private void OnPlayPressed()
    {
        GameManager.Instance.Reset(); // partida nova: zera pontos e vidas
        GetTree().ChangeSceneToFile("res://Scenes/World/mapa_1.tscn");
    }

    // Conectado ao signal pressed do botão Opções
    private void OnOptionsPressed()
    {
        GetTree().ChangeSceneToFile("res://Scenes/UI/options.tscn");
    }

    // Conectado ao signal pressed do botão Sair
    private void OnQuitPressed()
    {
        GetTree().Quit(); // fecha o jogo
    }
}
