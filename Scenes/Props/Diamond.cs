using Godot;

// Diamante coletável: gira no lugar para chamar atenção (regra da paleta: amarelo = "pegue").
public partial class Diamond : Area3D
{
    [Export] public float SpinSpeed = 2f; // radianos por segundo

    public override void _Process(double delta)
    {
        RotateY(SpinSpeed * (float)delta);
    }
}
