import { BadRequestException, UnauthorizedException } from '@nestjs/common';
import { AuthService } from './auth.service';
import { SupabaseService } from '../supabase/supabase.service';

describe('AuthService', () => {
  const signInWithPassword = jest.fn();
  const signOut = jest.fn();
  const resetPasswordForEmail = jest.fn();
  let service: AuthService;

  beforeEach(() => {
    jest.resetAllMocks();

    const supabaseService = {
      publicClient: {
        auth: {
          signInWithPassword,
          resetPasswordForEmail,
        },
      },
      adminClient: {
        auth: {
          admin: {
            signOut,
          },
        },
      },
    } as unknown as SupabaseService;

    service = new AuthService(supabaseService);
  });

  it('retorna unauthorized quando o login falha no provedor', async () => {
    signInWithPassword.mockResolvedValue({
      data: { session: null },
      error: { message: 'Invalid login credentials' },
    });

    await expect(
      service.login({ email: 'voluntario@example.com', password: 'senha123' }),
    ).rejects.toBeInstanceOf(UnauthorizedException);
  });

  it('retorna unauthorized quando o logout recebe token invalido', async () => {
    signOut.mockResolvedValue({
      error: { message: 'Invalid JWT' },
    });

    await expect(service.logout('token-invalido')).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
  });

  it('retorna bad request quando a recuperacao de senha falha', async () => {
    resetPasswordForEmail.mockResolvedValue({
      error: { message: 'Email rate limit exceeded' },
    });

    await expect(
      service.enviarRecuperacaoSenha('voluntario@example.com'),
    ).rejects.toBeInstanceOf(BadRequestException);
  });
});
