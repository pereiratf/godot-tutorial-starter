using Godot;

// Botão que troca a tecla de uma ação do InputMap: clique nele e aperte a tecla nova.
public partial class RemapButton : Button
{
    [Export] public string Action = "jump";
    private bool _waiting;

    public override void _Ready() => UpdateLabel();

    // Signal "pressed" do próprio botão
    private void OnPressed()
    {
        _waiting = true;
        Text = "Pressione uma tecla...";
    }

    public override void _Input(InputEvent @event)
    {
        if (!_waiting || @event is not InputEventKey { Pressed: true } key)
            return;

        InputMap.ActionEraseEvents(Action);   // remove o mapeamento antigo
        InputMap.ActionAddEvent(Action, key);  // grava a tecla nova
        _waiting = false;
        UpdateLabel();
        GetViewport().SetInputAsHandled();     // não deixa a tecla "vazar" para o jogo
    }

    private void UpdateLabel()
    {
        var events = InputMap.ActionGetEvents(Action);
        // Mostra o nome da tecla física ("Space", "W"...), igual em qualquer layout de teclado
        Text = events.Count > 0 && events[0] is InputEventKey k
            ? OS.GetKeycodeString(k.PhysicalKeycode)
            : "—";
    }
}
