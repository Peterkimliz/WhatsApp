//
//  SuperBaseClient.swift
//  WhatsApp
//
//  Created by Apple on 01/12/2026.
//

import Foundation
import Supabase

@MainActor
final class SupabaseClientProvider{
    static let shared = SupabaseClientProvider()
    private init() {}

    private var _client: SupabaseClient?

    func client() async throws -> SupabaseClient {
        if let _client { return _client }

        let settings = try await AppSettingsService.shared.fetchAppSettings()
        let client = SupabaseClient(
            supabaseURL: URL(string: settings.supabaseUrl)!,
            supabaseKey: settings.sbPublishable
        )
        _client = client
        return client
    }
}
