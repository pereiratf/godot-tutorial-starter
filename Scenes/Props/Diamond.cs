using Godot;

// Diamante coletável: gira no lugar para chamar atenção (regra da paleta: amarelo = "pegue").
public partial class Diamond : Area3D
{
    [Export] public float SpinSpeed = 2f; // radianos por segundo

    public override void _Process(double delta)
    {
        RotateY(SpinSpeed * (float)delta);
    }

    // Conectado ao signal body_entered da própria Area3D (aba Node > Signals)
    private void OnBodyEntered(Node3D body)
    {
        // Só o Player coleta: qualquer outro corpo que encostar é ignorado
        if (body.IsInGroup("player"))
        {
            // (No Módulo 05: somar pontos no HUD aqui)
            QueueFree(); // remove o diamante da cena
        }
    }
}
