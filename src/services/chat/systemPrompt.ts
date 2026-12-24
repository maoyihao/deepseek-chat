import { request } from '../api/client.js'

const DEFAULT_SYSTEM_PROMPT = '该助手为DeepSeek，由深度求索公司创造。'

/** 每次生成都读取当前挂载的文件。未挂载时 Nginx 返回 204。 */
export const getSystemPrompt = async (signal: AbortSignal): Promise<string> => {
  if (!__SYSTEM_PROMPT_PATH__) {
    return DEFAULT_SYSTEM_PROMPT
  }
  const response = await request(__SYSTEM_PROMPT_PATH__, {
    cache: 'no-store',
    mode: 'same-origin',
    signal,
  })
  if (!response.headers.get('Content-Type')?.startsWith('text/plain')) {
    return DEFAULT_SYSTEM_PROMPT
  }
  return (await response.text()).trim() || DEFAULT_SYSTEM_PROMPT
}
