// SheetColumns.swift
//
// Puts the cards of the Settings, Stats and About screens in two columns on
// the Mac and Apple TV, where the screens are wide, so the pages are about
// half as long. iPhone and iPad keep one column in the same order: the
// leading cards first, then the trailing ones.

import SwiftUI

/// Two columns of cards side by side on wide platforms, one column elsewhere.
struct SheetColumns<Leading: View, Trailing: View>: View {
    @ViewBuilder let leading: Leading
    @ViewBuilder let trailing: Trailing

    var body: some View {
        if SheetLayout.usesTwoColumns {
            HStack(alignment: .top, spacing: SheetLayout.columnSpacing) {
                VStack(alignment: .leading, spacing: SheetLayout.cardSpacing) {
                    leading
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                VStack(alignment: .leading, spacing: SheetLayout.cardSpacing) {
                    trailing
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        } else {
            VStack(alignment: .leading, spacing: SheetLayout.cardSpacing) {
                leading
                trailing
            }
        }
    }
}
