using Godot;

public partial class Player : CharacterBody3D
{
    [Export] public float Gravity = 20f; // metros/segundo²; no 3D o Y aponta para CIMA

    private Vector3 _velocity;

    public override void _PhysicsProcess(double delta)
    {
        _velocity = Velocity;  // relê o estado que o MoveAndSlide resolveu

        // Gravidade só no ar: puxa o Y para baixo (negativo)
        if (!IsOnFloor())
            _velocity.Y -= Gravity * (float)delta;

        Velocity = _velocity;  // grava de volta
        MoveAndSlide();        // move o corpo e resolve as colisões
    }
}
