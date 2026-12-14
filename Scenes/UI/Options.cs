using Godot;

public partial class Options : Control
{
    private const string Path = "user://settings.cfg";

    public override void _Ready()
    {
        // Os controles começam mostrando o estado ATUAL (que pode ter vindo do arquivo salvo).
        // SetValueNoSignal/SetPressedNoSignal: muda o controle sem disparar o signal (e sem salvar à toa).
        int bus = AudioServer.GetBusIndex("Master");
        GetNode<HSlider>("%VolumeSlider").SetValueNoSignal(Mathf.DbToLinear(AudioServer.GetBusVolumeDb(bus)));
        GetNode<CheckButton>("%FullscreenCheck").SetPressedNoSignal(
            DisplayServer.WindowGetMode() == DisplayServer.WindowMode.Fullscreen);
        GetNode<Button>("%BackButton").GrabFocus();
    }

    // Signal "value_changed" do HSlider de volume (0..1)
    private void OnMasterVolumeChanged(double value)
    {
        int bus = AudioServer.GetBusIndex("Master");
        AudioServer.SetBusVolumeDb(bus, Mathf.LinearToDb((float)value));
        Save();
    }

    // Signal "toggled" do CheckButton de tela cheia (Alt+Enter também funciona no Godot 4.8)
    private void OnFullscreenToggled(bool on)
    {
        DisplayServer.WindowSetMode(on
            ? DisplayServer.WindowMode.Fullscreen
            : DisplayServer.WindowMode.Windowed);
        Save();
    }

    // Signal "pressed" do botão Voltar
    private void OnBackPressed()
    {
        SceneTransition.Instance.ChangeScene("res://Scenes/UI/main_menu.tscn");
    }

    private void Save()
    {
        var cfg = new ConfigFile();
        int bus = AudioServer.GetBusIndex("Master");
        cfg.SetValue("audio", "master_db", AudioServer.GetBusVolumeDb(bus));
        cfg.SetValue("video", "fullscreen",
            DisplayServer.WindowGetMode() == DisplayServer.WindowMode.Fullscreen);
        cfg.Save(Path);
    }
}
