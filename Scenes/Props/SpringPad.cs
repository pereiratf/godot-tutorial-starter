using Godot;

// Mola: arremessa o Player para cima. Quem aplica o impulso é o próprio Player (Bounce).
public partial class SpringPad : Area3D
{
    [Export] public float Force = 18f; // velocidade para cima (~8 m de altura)

    // Conectado ao signal body_entered da própria Area3D
    private void OnBodyEntered(Node3D body)
    {
        if (body is Player player)
            player.Bounce(Force);
    }
}
