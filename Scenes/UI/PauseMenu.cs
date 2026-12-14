using Godot;

// Menu de pausa. O node tem Process > Mode = Always: continua rodando com o jogo pausado
// (senão, depois de pausar, ninguém conseguiria despausar).
public partial class PauseMenu : CanvasLayer
{
    public override void _Ready() => Visible = false;

    public override void _UnhandledInput(InputEvent @event)
    {
        if (@event.IsActionPressed("pause"))
            Toggle();
    }

    private void Toggle()
    {
        bool paused = !GetTree().Paused;
        GetTree().Paused = paused; // congela / descongela o jogo
        Visible = paused;          // mostra / esconde o menu
        if (paused)
            GetNode<Button>("%ResumeButton").GrabFocus();
    }

    // Botão Continuar
    private void OnResumePressed() => Toggle();

    // Botão Sair para o menu
    private void OnQuitToMenuPressed()
    {
        GetTree().Paused = false; // SEMPRE despause antes de trocar de cena
        SceneTransition.Instance.ChangeScene("res://Scenes/UI/main_menu.tscn");
    }
}
