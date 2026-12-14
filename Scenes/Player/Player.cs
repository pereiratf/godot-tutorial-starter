using Godot;

public partial class Player : CharacterBody3D
{
    private Vector3 _velocity;

    public override void _PhysicsProcess(double delta)
    {
        _velocity = Velocity;  // relê o estado que o MoveAndSlide resolveu

        // ... aqui entram gravidade, movimento e pulo ...

        Velocity = _velocity;  // grava de volta
        MoveAndSlide();        // move o corpo e resolve as colisões
    }
}
