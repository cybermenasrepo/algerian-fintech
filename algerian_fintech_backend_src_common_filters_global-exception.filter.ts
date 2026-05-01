import {
  ExceptionFilter,
  Catch,
  ArgumentsHost,
  HttpException,
  HttpStatus,
  Logger,
} from '@nestjs/common';
import { Request, Response } from 'express';
import { QueryFailedError } from 'typeorm';

@Catch()
export class GlobalExceptionFilter implements ExceptionFilter {
  private readonly logger = new Logger(GlobalExceptionFilter.name);

  catch(exception: unknown, host: ArgumentsHost) {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse<Response>();
    const request = ctx.getRequest<Request>();

    let status = HttpStatus.INTERNAL_SERVER_ERROR;
    let message = 'Une erreur interne est survenue';
    let errors: Record<string, string[]> | undefined;

    if (exception instanceof HttpException) {
      status = exception.getStatus();
      const body = exception.getResponse();
      if (typeof body === 'string') {
        message = body;
      } else if (typeof body === 'object' && body !== null) {
        const b = body as Record<string, unknown>;
        message = (b['message'] as string) ?? message;
        // ValidationPipe produces an array of messages
        if (Array.isArray(b['message'])) {
          errors = this.transformValidationErrors(b['message'] as string[]);
          message = 'Données invalides';
        }
      }
    } else if (exception instanceof QueryFailedError) {
      // Unique constraint violation
      if ((exception as any).code === '23505') {
        status = HttpStatus.CONFLICT;
        message = 'Cette ressource existe déjà';
      }
    } else {
      this.logger.error(exception);
    }

    response.status(status).json({
      success: false,
      statusCode: status,
      message,
      ...(errors && { errors }),
      timestamp: new Date().toISOString(),
      path: request.url,
    });
  }

  private transformValidationErrors(messages: string[]): Record<string, string[]> {
    return messages.reduce(
      (acc, msg) => {
        const parts = msg.split(' ');
        const field = parts[0] ?? 'field';
        acc[field] = [...(acc[field] ?? []), msg];
        return acc;
      },
      {} as Record<string, string[]>,
    );
  }
}
