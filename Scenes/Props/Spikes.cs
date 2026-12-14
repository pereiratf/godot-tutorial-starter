using Godot;

// Espinhos: encostou, tomou dano (regra da paleta: vermelho = "evite").
public partial class Spikes : Area3D
{
    // Conectado ao signal body_entered da própria Area3D
    private void OnBodyEntered(Node3D body)
    {
        // "is Player player" testa o tipo E já converte: dentro do if, player é um Player
        if (body is Player player)
            player.TakeDamage();
    }
}
