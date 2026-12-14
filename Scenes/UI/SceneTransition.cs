using Godot;
using System.Threading.Tasks;

// Autoload (com cena): escurece a tela, troca de cena por trás e clareia de novo.
public partial class SceneTransition : CanvasLayer
{
    public static SceneTransition Instance { get; private set; }

    private ColorRect _fade;
    private bool _busy;

    public override void _Ready()
    {
        Instance = this;
        _fade = GetNode<ColorRect>("Fade");
        _fade.Modulate = new Color(1, 1, 1, 0); // começa transparente
    }

    public async void ChangeScene(string path)
    {
        if (_busy)
            return; // dois cliques seguidos não disparam duas trocas
        _busy = true;
        await FadeTo(1f);                  // escurece
        GetTree().ChangeSceneToFile(path); // troca escondido
        await FadeTo(0f);                  // clareia
        _busy = false;
    }

    private async Task FadeTo(float alpha)
    {
        Tween tween = CreateTween();
        tween.TweenProperty(_fade, "modulate:a", alpha, 0.3f);
        await ToSignal(tween, Tween.SignalName.Finished);
    }
}
