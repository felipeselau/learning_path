import { Injectable, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

export interface ChatMessage {
  role: 'system' | 'user' | 'assistant';
  content: string;
}

@Injectable()
export class GroqService {
  private readonly apiKey: string;
  private readonly model: string;

  constructor(config: ConfigService) {
    this.apiKey = config.getOrThrow<string>('GROQ_API_KEY');
    this.model = config.get<string>('GROQ_MODEL') ?? 'llama-3.1-8b-instant';
  }

  async chat(
    messages: ChatMessage[],
    opts: { temperature?: number; maxTokens?: number } = {},
  ): Promise<string> {
    const res = await fetch(
      'https://api.groq.com/openai/v1/chat/completions',
      {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${this.apiKey}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          model: this.model,
          messages,
          temperature: opts.temperature ?? 0.7,
          max_tokens: opts.maxTokens ?? 1024,
        }),
      },
    );

    if (!res.ok) {
      const body = await res.text();
      const detail = `Groq ${res.status} (${this.model}): ${body}`;
      console.error('[GroqService]', detail);
      throw new ServiceUnavailableException(detail);
    }

    const data = (await res.json()) as {
      choices: { message: { content: string } }[];
    };
    if (!data.choices?.length) {
      throw new ServiceUnavailableException('Empty Groq response');
    }
    return data.choices[0].message.content;
  }

  static extractJson(raw: string): string {
    let s = raw.trim();
    if (s.startsWith('```json')) s = s.slice('```json'.length);
    if (s.startsWith('```')) s = s.slice(3);
    if (s.endsWith('```')) s = s.slice(0, -3);
    return s.trim();
  }

  static isReady(content: string): boolean {
    return content.includes('[READY]');
  }
}
