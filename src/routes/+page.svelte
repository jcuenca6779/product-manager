<script>
  import { onMount } from 'svelte';
  import { supabase } from '$lib/supabase';
  import Navbar from '$lib/components/Navbar.svelte';
  import AuthForm from '$lib/components/AuthForm.svelte';
  import ProductForm from '$lib/components/ProductForm.svelte';

  let user = $state(null);
  let loading = $state(true);
  let busy = $state(false);
  let message = $state('');
  let errorMessage = $state('');

  onMount(() => {
    if (!supabase) {
      loading = false;
      return;
    }
    // INITIAL_SESSION también recupera una sesión existente al recargar.
    const { data: { subscription } } = supabase.auth.onAuthStateChange((event, session) => {
      user = session?.user ?? null;
      loading = false;
      if (event === 'SIGNED_OUT') message = 'Sesión cerrada correctamente.';
    });
    return () => subscription.unsubscribe();
  });

  async function logout() {
    busy = true;
    errorMessage = '';
    message = '';
    try {
      const { error } = await supabase.auth.signOut();
      if (error) throw error;
      user = null;
      message = 'Sesión cerrada correctamente.';
    } catch (error) {
      errorMessage = `No se pudo cerrar sesión: ${error.message}`;
    } finally {
      busy = false;
    }
  }
</script>

<svelte:head><title>Product Manager</title></svelte:head>

<div class="bg-light min-vh-100">
  <Navbar {user} {busy} onlogout={logout} />
  <main class="container py-5">
    {#if message}<div class="alert alert-success mx-auto" style="max-width: 680px;" role="status">{message}</div>{/if}
    {#if errorMessage}<div class="alert alert-danger mx-auto" style="max-width: 680px;" role="alert">{errorMessage}</div>{/if}
    {#if !supabase}
      <div class="alert alert-warning">Configura las variables VITE_SUPABASE_URL y VITE_SUPABASE_ANON_KEY en el archivo .env y reinicia el servidor.</div>
    {:else if loading}
      <p class="text-center text-secondary" role="status">Comprobando sesión...</p>
    {:else if user}
      {#key user.id}<ProductForm />{/key}
    {:else}
      <AuthForm onmessage={(value) => { message = value; errorMessage = ''; }} />
    {/if}
  </main>
</div>
