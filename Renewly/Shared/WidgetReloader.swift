//
//  WidgetReloader.swift
//  Renewly
//
//  Only the app target links WidgetKit for the purpose of poking the
//  widget to refresh — this file lives in the shared group but the call
//  is a no-op if the extension isn't installed yet.
//

import WidgetKit

enum WidgetReloader {
    static func reloadAll() {
        WidgetCenter.shared.reloadAllTimelines()
    }
}
