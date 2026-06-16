import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';
import { AppModule } from '../src/app.module';

describe('AppController (e2e)', () => {
  type ProtectedMethod = 'GET' | 'POST' | 'PATCH' | 'DELETE';

  let app: INestApplication<App>;
  const uuid = '11111111-1111-1111-1111-111111111111';

  beforeAll(() => {
    process.env.SUPABASE_URL = 'https://example.supabase.co';
    process.env.SUPABASE_ANON_KEY = 'test-anon-key';
    process.env.SUPABASE_SERVICE_ROLE_KEY = 'test-service-role-key';
  });

  beforeEach(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleFixture.createNestApplication();
    await app.init();
  });

  it('/ (GET)', () => {
    return request(app.getHttpServer())
      .get('/')
      .expect(200)
      .expect('Hello World!');
  });

  const protectedRoutes: Array<[ProtectedMethod, string]> = [
    ['GET', '/auth/me'],
    ['GET', '/ongs/minha'],
    ['PATCH', '/ongs/minha/reenviar-analise'],
    ['DELETE', '/ongs/minha'],
    ['GET', '/ongs/admin/analises'],
    ['GET', '/oportunidades/minhas'],
    ['GET', `/oportunidades/minhas/${uuid}`],
    ['POST', '/oportunidades'],
    ['PATCH', `/oportunidades/${uuid}`],
    ['POST', `/inscricoes/oportunidades/${uuid}`],
    ['GET', '/inscricoes/minhas'],
    ['PATCH', `/inscricoes/${uuid}/cancelar`],
    ['GET', `/inscricoes/oportunidades/${uuid}`],
    ['PATCH', `/inscricoes/${uuid}/avaliar`],
    ['GET', '/presencas/minhas'],
    ['GET', `/presencas/oportunidades/${uuid}`],
    ['PATCH', `/presencas/oportunidades/${uuid}`],
  ];

  function callProtectedRoute(method: ProtectedMethod, path: string) {
    const server = request(app.getHttpServer());

    switch (method) {
      case 'GET':
        return server.get(path);
      case 'POST':
        return server.post(path);
      case 'PATCH':
        return server.patch(path);
      case 'DELETE':
        return server.delete(path);
    }
  }

  it.each(protectedRoutes)(
    '%s %s requires bearer authentication',
    (method, path) => {
      return callProtectedRoute(method, path)
        .expect(401)
        .expect(({ body }) => {
          expect(body.message).toBe('Authorization Bearer token ausente.');
        });
    },
  );

  afterEach(async () => {
    await app?.close();
  });
});
