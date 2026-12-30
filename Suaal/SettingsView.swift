import SwiftUI

struct SettingsView: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var confirmReset = false
    @State private var offer: Offer?

    var body: some View {
        Page(title: "Settings") {
            Txt("Your name", .heading)
            NameField(name: Binding(get: { store.data.name }, set: { store.data.name = $0 }))
            Txt("Reminders", .heading)
            ReminderEditor(reminder: reminder)
            Txt("How you read stories", .heading)
            DepthOptions(depth: Binding(get: { store.data.depth }, set: { store.data.depth = $0 }))
            Txt("Your plan", .heading)
            if store.isFree {
                WideBox(icon: "lock.open.fill", title: "You're on the free version", detail: "See what the full version has", trailing: "") { offer = Offer(id: "Open every story and game") }
            } else {
                AppButton("Go back to the free version (mock-up only)", tone: .light) { store.data.paid = false }
            }
            AppButton("Start again from onboarding", tone: .light) { confirmReset = true }
            Txt("Mock-up 3. The stories are still being reviewed.", .small, color: Palette.muted)
        } footer: {
            EmptyView()
        }
        .confirmationDialog("Clear your progress and start again?", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("Start again", role: .destructive) {
                dismiss()       // or this sheet would sit on top of the first page
                store.startAgain()
            }
            Button("Cancel", role: .cancel) {}
        }
        .offer($offer)
    }

    private var reminder: Binding<Reminder> {
        Binding(get: { store.data.reminder }, set: { store.setReminder($0) })
    }
}

struct NameField: View {
    @Binding var name: String

    var body: some View {
        TextField("Your first name", text: $name)
            .font(TextStyle.body.font)
            .foregroundStyle(Palette.ink)
            .textInputAutocapitalization(.words)
            .autocorrectionDisabled()
            .submitLabel(.done)
            .padding(.horizontal, Space.md)
            .frame(minHeight: 56)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Radius.md, style: .continuous).strokeBorder(Palette.line, lineWidth: 1.5))
    }
}

struct ReminderEditor: View {
    @Binding var reminder: Reminder

    var body: some View {
        VStack(spacing: Space.sm) {
            HowOftenOptions(reminder: $reminder)
            if reminder.often != .never { WhenOptions(reminder: $reminder) }
        }
        .animation(.easeOut(duration: 0.25), value: reminder.often)
    }
}

struct HowOftenOptions: View {
    @Binding var reminder: Reminder

    var body: some View {
        VStack(spacing: Space.sm) {
            OptionRow(title: "Every day", icon: "sun.max.fill", selected: reminder.often == .daily) { reminder.often = .daily }
            OptionRow(title: "Weekly", subtitle: "On the days you pick", icon: "calendar", selected: reminder.often == .weekly) { reminder.often = .weekly }
            OptionRow(title: "No, thank you", icon: "bell.slash.fill", selected: reminder.often == .never) { reminder.often = .never }
        }
    }
}

/// Days of the week, if they want some, and any time of day.
struct WhenOptions: View {
    @Binding var reminder: Reminder

    private var time: Binding<Date> {
        Binding(
            get: { Calendar.current.date(bySettingHour: reminder.hour, minute: reminder.minute, second: 0, of: Date()) ?? Date() },
            set: { date in
                var next = reminder
                next.hour = Calendar.current.component(.hour, from: date)
                next.minute = Calendar.current.component(.minute, from: date)
                reminder = next
            }
        )
    }

    var body: some View {
        CardBox {
            if reminder.often == .weekly {
                Txt("Which days?", .bodyStrong)
                Flow {
                    ForEach(1...7, id: \.self) { day in
                        Chip(label: Reminder.dayNames[day - 1], selected: reminder.days.contains(day)) { toggle(day) }
                    }
                }
            }
            Txt("What time?", .bodyStrong)
            DatePicker("Time", selection: time, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .frame(minWidth: 0, maxWidth: .infinity)        // the wheel is wider than a small phone's card
                .clipped()
        }
    }

    private func toggle(_ day: Int) {
        if !reminder.days.contains(day) {
            reminder.days.append(day)
        } else if reminder.days.count > 1 {
            reminder.days.removeAll { $0 == day }
        }
    }
}
