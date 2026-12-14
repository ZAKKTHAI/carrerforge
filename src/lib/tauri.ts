import { invoke } from '@tauri-apps/api/core';
export const isTauri = () => '__TAURI_INTERNALS__' in window;
export async function call<T>(command:string,args?:Record<string,unknown>):Promise<T>{if(!isTauri())throw new Error('この操作はTauriデスクトップアプリで利用できます。');return invoke<T>(command,args)}
