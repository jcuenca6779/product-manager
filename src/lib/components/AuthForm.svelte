<script>
  import { supabase } from '$lib/supabase';
  let { onmessage } = $props();
  let mode = $state('login');
  let email = $state('');
  let password = $state('');
  let busy = $state(false);
  let errorMessage = $state('');

  function changeMode(next) {
    mode = next;
    errorMessage = '';
    password = '';
    onmessage('');
  }

  async function submit(event) {
    event.preventDefault();
    errorMessage = '';
    onmessage('');

    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim())) {
      errorMessage = 'Ingresa un correo electrónico válido.';
      return;
    }
    if (password.length < 6) {
      errorMessage = 'La contraseña debe tener al menos 6 caracteres.';
      return;
    }

    busy = true;
    try {
      if (mode === 'register') {
        const { data, error } = await supabase.auth.signUp({
          email: email.trim(), password,
          options: { emailRedirectTo: window.location.origin }
        });
        if (error) throw error;
        if (data.session) {
          onmessage('Registro completado. Sesión iniciada correctamente.');
        } else {
          onmessage('Solicitud de registro completada. Revisa tu correo para confirmar la cuenta antes de iniciar sesión.');
          mode = 'login';
        }
      } else {
        const { error } = await supabase.auth.signInWithPassword({ email: email.trim(), password });
        if (error) throw error;
        onmessage('Inicio de sesión exitoso.');
      }
      password = '';
    } catch (error) {
      const messages = {
        invalid_credentials: 'Correo o contraseña incorrectos.',
        email_not_confirmed: 'Confirma tu correo electrónico antes de iniciar sesión.',
        user_already_exists: 'Este correo ya está registrado.',
        weak_password: 'La contraseña no cumple los requisitos de seguridad.',
        over_email_send_rate_limit: 'Has solicitado demasiados correos. Intenta más tarde.'
      };
      errorMessage = messages[error.code] || `No se pudo completar la operación: ${error.message || 'Error desconocido'}`;
    } finally {
      busy = false;
    }
  }
</script>

<div class="card shadow-sm mx-auto" style="max-width: 440px;">
  <div class="card-body p-4">
    <h1 class="h4 mb-2">{mode === 'login' ? 'Iniciar sesión' : 'Crear cuenta'}</h1>
    <p class="text-secondary mb-4">Accede para registrar tus productos.</p>
    {#if errorMessage}<div class="alert alert-danger" role="alert">{errorMessage}</div>{/if}
    <form onsubmit={submit} novalidate>
      <div class="mb-3">
        <label for="email" class="form-label">Correo electrónico</label>
        <input id="email" type="email" class="form-control" bind:value={email} autocomplete="email" required disabled={busy} placeholder="correo@ejemplo.com" />
      </div>
      <div class="mb-3">
        <label for="password" class="form-label">Contraseña</label>
        <input id="password" type="password" class="form-control" bind:value={password} autocomplete={mode === 'login' ? 'current-password' : 'new-password'} minlength="6" required disabled={busy} />
        <div class="form-text">Mínimo 6 caracteres.</div>
      </div>
      <button type="submit" class="btn btn-primary w-100" disabled={busy}>
        {busy ? 'Procesando...' : mode === 'login' ? 'Iniciar sesión' : 'Registrarse'}
      </button>
    </form>
    <div class="text-center mt-3">
      <button type="button" class="btn btn-link" disabled={busy} onclick={() => changeMode(mode === 'login' ? 'register' : 'login')}>
        {mode === 'login' ? '¿No tienes cuenta? Regístrate' : '¿Ya tienes cuenta? Inicia sesión'}
      </button>
    </div>
  </div>
</div>
